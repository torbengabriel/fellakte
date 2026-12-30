using Fellakte.Domain.Weather;

namespace Fellakte.Application.Weather;

/// <summary>Raw forecast as delivered by a weather provider.</summary>
public sealed record WeatherForecast(
    CurrentWeather Current,
    IReadOnlyList<HourlyPrecipitation> Precipitation,
    IReadOnlyList<HourlyWeather> Hours,
    IReadOnlyList<DailyWeather> Days);

/// <param name="Temperature">In degrees Celsius.</param>
/// <param name="ApparentTemperature">What the temperature feels like, in degrees Celsius.</param>
/// <param name="WindSpeed">In kilometers per hour.</param>
/// <param name="WindDirection">Where the wind comes from, in degrees: 0 is north, 90 is east.</param>
public sealed record CurrentWeather(
    double Temperature,
    double ApparentTemperature,
    WeatherCondition Condition,
    bool IsDay,
    double WindSpeed,
    double WindDirection);

/// <summary>The weather at one moment.</summary>
/// <param name="Temperature">In degrees Celsius.</param>
public sealed record HourlyWeather(
    DateTimeOffset Time, double Temperature, WeatherCondition Condition, bool IsDay);

/// <summary>One day at the place of the forecast, in its own time zone.</summary>
/// <param name="Condition">The most severe weather of the day.</param>
/// <param name="Precipitation">Rain and melted snow in millimeters.</param>
/// <param name="PrecipitationProbability">In percent, if known.</param>
/// <param name="Sunrise"><c>null</c> if the sun does not rise, e.g. in the polar night.</param>
public sealed record DailyWeather(
    DateOnly Date,
    WeatherCondition Condition,
    double MaxTemperature,
    double MinTemperature,
    double Precipitation,
    int? PrecipitationProbability,
    DateTimeOffset? Sunrise,
    DateTimeOffset? Sunset);

/// <summary>Precipitation expected in the hour that begins at <paramref name="Start"/>.</summary>
/// <param name="Rain">In millimeters.</param>
/// <param name="Snow">In centimeters.</param>
/// <param name="Probability">In percent, if known.</param>
public sealed record HourlyPrecipitation(DateTimeOffset Start, double Rain, double Snow, int? Probability)
{
    public DateTimeOffset End => Start.AddHours(1);
}
