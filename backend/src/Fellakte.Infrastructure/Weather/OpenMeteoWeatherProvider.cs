using System.Globalization;
using System.Net.Http.Json;
using System.Text.Json;
using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;

namespace Fellakte.Infrastructure.Weather;

/// <summary>Gets the weather from https://open-meteo.com, which needs no account or API key.</summary>
internal sealed class OpenMeteoWeatherProvider(HttpClient http) : IWeatherProvider
{
    /// <summary>The first value is about the past hour, which leaves the current hour and a full day.</summary>
    private const int ForecastHours = 26;

    public async Task<WeatherForecast> GetForecastAsync(
        Coordinates coordinates, CancellationToken cancellationToken)
    {
        var url = string.Create(CultureInfo.InvariantCulture,
            $"v1/forecast?latitude={coordinates.Latitude}&longitude={coordinates.Longitude}" +
            $"&current=temperature_2m,weather_code,is_day" +
            $"&hourly=rain,showers,snowfall,precipitation_probability" +
            $"&forecast_hours={ForecastHours}&timeformat=unixtime");

        try
        {
            var response = await http.GetFromJsonAsync<OpenMeteoResponse>(url, cancellationToken)
                ?? throw new JsonException("The answer is empty.");
            return new WeatherForecast(ToCurrent(response.Current), ToHours(response.Hourly));
        }
        catch (Exception exception) when (
            exception is HttpRequestException or JsonException
            // A timeout of the HTTP client, not a caller who gave up.
            || (exception is OperationCanceledException && !cancellationToken.IsCancellationRequested))
        {
            throw new WeatherUnavailableException(exception);
        }
    }

    private static CurrentWeather ToCurrent(OpenMeteoCurrent current) =>
        new(current.Temperature, ToCondition(current.WeatherCode), current.IsDay != 0);

    private static List<HourlyPrecipitation> ToHours(OpenMeteoHourly hourly)
    {
        var count = hourly.Time.Length;
        if (hourly.Rain.Length != count || hourly.Showers.Length != count
            || hourly.Snowfall.Length != count || hourly.Probability.Length != count)
        {
            throw new JsonException("The hourly values are incomplete.");
        }

        return
        [
            .. Enumerable.Range(0, count).Select(i => new HourlyPrecipitation(
                // Open-Meteo gives the sum of the preceding hour: the value for 14:00 fell from 13:00 on.
                DateTimeOffset.FromUnixTimeSeconds(hourly.Time[i]).AddHours(-1),
                (hourly.Rain[i] ?? 0) + (hourly.Showers[i] ?? 0),
                hourly.Snowfall[i] ?? 0,
                (int?)hourly.Probability[i])),
        ];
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
