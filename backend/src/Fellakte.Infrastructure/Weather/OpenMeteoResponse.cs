using System.Text.Json.Serialization;

namespace Fellakte.Infrastructure.Weather;

/// <summary>The parts of the answer that are used, see https://open-meteo.com/en/docs.</summary>
internal sealed record OpenMeteoResponse(
    [property: JsonRequired] OpenMeteoCurrent Current,
    [property: JsonRequired] OpenMeteoHourly Hourly);

internal sealed record OpenMeteoCurrent(
    [property: JsonPropertyName("temperature_2m"), JsonRequired] double Temperature,
    [property: JsonPropertyName("weather_code")] int? WeatherCode,
    [property: JsonPropertyName("is_day")] int? IsDay);

internal sealed record OpenMeteoHourly(
    [property: JsonRequired] long[] Time,
    [property: JsonRequired] double?[] Rain,
    [property: JsonRequired] double?[] Showers,
    [property: JsonRequired] double?[] Snowfall,
    [property: JsonPropertyName("precipitation_probability"), JsonRequired] double?[] Probability);
