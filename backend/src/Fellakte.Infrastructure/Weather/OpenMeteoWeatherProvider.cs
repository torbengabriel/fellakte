using System.Globalization;
using System.Text.Json;
using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;

namespace Fellakte.Infrastructure.Weather;

/// <summary>Gets the weather from https://open-meteo.com, which needs no account or API key.</summary>
internal sealed class OpenMeteoWeatherProvider(HttpClient http) : IWeatherProvider
{
    /// <summary>The first value is about the past hour, which leaves the current hour and a full day.</summary>
    private const int ForecastHours = 26;

    private const int ForecastDays = 5;

    public Task<WeatherForecast> GetForecastAsync(
        Coordinates coordinates, CancellationToken cancellationToken)
    {
        var url = string.Create(CultureInfo.InvariantCulture,
            $"v1/forecast?latitude={coordinates.Latitude}&longitude={coordinates.Longitude}" +
            $"&current=temperature_2m,apparent_temperature,weather_code,is_day,wind_speed_10m,wind_direction_10m" +
            $"&hourly=temperature_2m,weather_code,is_day,rain,showers,snowfall,precipitation_probability" +
            $"&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum," +
            $"precipitation_probability_max,sunrise,sunset" +
            $"&forecast_hours={ForecastHours}&forecast_days={ForecastDays}&timeformat=unixtime&timezone=auto");

        return http.GetAsync<OpenMeteoResponse, WeatherForecast>(url, ToForecast, cancellationToken);
    }

    private static WeatherForecast ToForecast(OpenMeteoResponse response) =>
        new(ToCurrent(response.Current),
            ToPrecipitation(response.Hourly),
            ToHours(response.Hourly),
            ToDays(response.Daily, TimeSpan.FromSeconds(response.UtcOffsetSeconds)));

    private static CurrentWeather ToCurrent(OpenMeteoCurrent current) =>
        new(current.Temperature, current.ApparentTemperature, ToCondition(current.WeatherCode),
            current.IsDay != 0, current.WindSpeed, current.WindDirection);

    private static List<HourlyPrecipitation> ToPrecipitation(OpenMeteoHourly hourly)
    {
        EnsureSameLength(
            hourly.Time, hourly.Rain, hourly.Showers, hourly.Snowfall, hourly.Probability);

        return
        [
            .. Enumerable.Range(0, hourly.Time.Length).Select(i => new HourlyPrecipitation(
                // Open-Meteo gives the sum of the preceding hour: the value for 14:00 fell from 13:00 on.
                DateTimeOffset.FromUnixTimeSeconds(hourly.Time[i]).AddHours(-1),
                (hourly.Rain[i] ?? 0) + (hourly.Showers[i] ?? 0),
                hourly.Snowfall[i] ?? 0,
                (int?)hourly.Probability[i])),
        ];
    }

    private static List<HourlyWeather> ToHours(OpenMeteoHourly hourly)
    {
        EnsureSameLength(hourly.Time, hourly.Temperature, hourly.WeatherCode, hourly.IsDay);

        return
        [
            .. from i in Enumerable.Range(0, hourly.Time.Length)
               let temperature = hourly.Temperature[i]
               where temperature is not null
               select new HourlyWeather(
                   DateTimeOffset.FromUnixTimeSeconds(hourly.Time[i]),
                   temperature.Value,
                   ToCondition(hourly.WeatherCode[i]),
                   hourly.IsDay[i] != 0),
        ];
    }

    private static List<DailyWeather> ToDays(OpenMeteoDaily daily, TimeSpan utcOffset)
    {
        EnsureSameLength(
            daily.Time, daily.WeatherCode, daily.MaxTemperature, daily.MinTemperature,
            daily.Precipitation, daily.Probability, daily.Sunrise, daily.Sunset);

        return
        [
            .. from i in Enumerable.Range(0, daily.Time.Length)
               let max = daily.MaxTemperature[i]
               let min = daily.MinTemperature[i]
               where max is not null && min is not null
               select new DailyWeather(
                   // Days start at midnight of the place, which is still the day before in UTC.
                   DateOnly.FromDateTime(DateTimeOffset.FromUnixTimeSeconds(daily.Time[i]).ToOffset(utcOffset).DateTime),
                   ToCondition(daily.WeatherCode[i]),
                   max.Value,
                   min.Value,
                   daily.Precipitation[i] ?? 0,
                   (int?)daily.Probability[i],
                   ToMoment(daily.Sunrise[i]),
                   ToMoment(daily.Sunset[i])),
        ];
    }

    private static DateTimeOffset? ToMoment(long? seconds) =>
        seconds is > 0 ? DateTimeOffset.FromUnixTimeSeconds(seconds.Value) : null;

    private static void EnsureSameLength(params Array[] columns)
    {
        if (columns.Any(column => column.Length != columns[0].Length))
        {
            throw new JsonException("The values of the forecast are incomplete.");
        }
    }

    /// <summary>Translates WMO weather codes.</summary>
    private static WeatherCondition ToCondition(int? code) => code switch
    {
        0 or 1 => WeatherCondition.Clear,
        2 => WeatherCondition.PartlyCloudy,
        3 => WeatherCondition.Cloudy,
        45 or 48 => WeatherCondition.Fog,
        51 or 53 or 55 => WeatherCondition.Drizzle,
        56 or 57 or 66 or 67 => WeatherCondition.FreezingRain,
        61 or 63 or 65 or 80 or 81 or 82 => WeatherCondition.Rain,
        71 or 73 or 75 or 77 or 85 or 86 => WeatherCondition.Snow,
        >= 95 and <= 99 => WeatherCondition.Thunderstorm,
        _ => WeatherCondition.Unknown,
    };
}
