using Fellakte.Domain.Weather;

namespace Fellakte.Application.Weather;

/// <summary>What you want to know before going outside.</summary>
/// <param name="Precipitation">Rain and snow in the next hours, in order. Empty if it stays dry.</param>
public sealed record WeatherReport(CurrentWeather Current, IReadOnlyList<PrecipitationPeriod> Precipitation);

/// <param name="Probability">Highest probability within the period in percent, if known.</param>
public sealed record PrecipitationPeriod(
    PrecipitationKind Kind, DateTimeOffset StartsAt, DateTimeOffset EndsAt, int? Probability);
