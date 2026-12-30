using System.Text.Json.Serialization;

namespace Fellakte.Infrastructure.Weather;

/// <summary>The parts of the answer that are used, see https://open-meteo.com/en/docs.</summary>
internal sealed record OpenMeteoResponse(
    [property: JsonPropertyName("utc_offset_seconds")] int UtcOffsetSeconds,
    [property: JsonRequired] OpenMeteoCurrent Current,
    [property: JsonRequired] OpenMeteoHourly Hourly,
    [property: JsonRequired] OpenMeteoDaily Daily);

internal sealed record OpenMeteoCurrent(
    [property: JsonPropertyName("temperature_2m"), JsonRequired] double Temperature,
    [property: JsonPropertyName("apparent_temperature"), JsonRequired] double ApparentTemperature,
    [property: JsonPropertyName("weather_code")] int? WeatherCode,
    [property: JsonPropertyName("is_day")] int? IsDay,
    [property: JsonPropertyName("wind_speed_10m"), JsonRequired] double WindSpeed,
    [property: JsonPropertyName("wind_direction_10m"), JsonRequired] double WindDirection);

internal sealed record OpenMeteoHourly(
    [property: JsonRequired] long[] Time,
    [property: JsonPropertyName("temperature_2m"), JsonRequired] double?[] Temperature,
    [property: JsonPropertyName("weather_code"), JsonRequired] int?[] WeatherCode,
    [property: JsonPropertyName("is_day"), JsonRequired] int?[] IsDay,
    [property: JsonRequired] double?[] Rain,
    [property: JsonRequired] double?[] Showers,
    [property: JsonRequired] double?[] Snowfall,
    [property: JsonPropertyName("precipitation_probability"), JsonRequired] double?[] Probability);

internal sealed record OpenMeteoDaily(
    [property: JsonRequired] long[] Time,
    [property: JsonPropertyName("weather_code"), JsonRequired] int?[] WeatherCode,
    [property: JsonPropertyName("temperature_2m_max"), JsonRequired] double?[] MaxTemperature,
    [property: JsonPropertyName("temperature_2m_min"), JsonRequired] double?[] MinTemperature,
    [property: JsonPropertyName("precipitation_sum"), JsonRequired] double?[] Precipitation,
    [property: JsonPropertyName("precipitation_probability_max"), JsonRequired] double?[] Probability,
    [property: JsonRequired] long?[] Sunrise,
    [property: JsonRequired] long?[] Sunset);
