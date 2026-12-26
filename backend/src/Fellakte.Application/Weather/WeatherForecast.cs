using Fellakte.Domain.Weather;

namespace Fellakte.Application.Weather;

/// <summary>Raw forecast as delivered by a weather provider.</summary>
public sealed record WeatherForecast(CurrentWeather Current, IReadOnlyList<HourlyPrecipitation> Hours);

/// <param name="Temperature">In degrees Celsius.</param>
public sealed record CurrentWeather(double Temperature, WeatherCondition Condition, bool IsDay);

/// <summary>Precipitation expected in the hour that begins at <paramref name="Start"/>.</summary>
/// <param name="Rain">In millimeters.</param>
/// <param name="Snow">In centimeters.</param>
/// <param name="Probability">In percent, if known.</param>
public sealed record HourlyPrecipitation(DateTimeOffset Start, double Rain, double Snow, int? Probability)
{
    public DateTimeOffset End => Start.AddHours(1);
}
