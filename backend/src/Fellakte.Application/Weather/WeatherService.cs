using Fellakte.Domain.Weather;

namespace Fellakte.Application.Weather;

public sealed class WeatherService(IWeatherProvider provider, TimeProvider clock) : IWeatherService
{
    /// <summary>Less than this per hour (mm of rain or cm of snow) counts as dry.</summary>
    private const double MinimumAmount = 0.1;

    private const int HoursAhead = 24;

    public async Task<WeatherReport> GetReportAsync(Coordinates coordinates, CancellationToken cancellationToken)
    {
        var forecast = await provider.GetForecastAsync(coordinates, cancellationToken);
        var now = clock.GetUtcNow();

        return new WeatherReport(
            forecast.Current,
            FindPeriods(forecast.Precipitation.Where(hour => hour.End > now)),
            [.. forecast.Hours.Where(hour => hour.Time > now).Take(HoursAhead)],
            forecast.Days);
    }

    /// <summary>Joins consecutive hours of the same kind, e.g. three rainy hours to one period.</summary>
    private static List<PrecipitationPeriod> FindPeriods(IEnumerable<HourlyPrecipitation> hours)
    {
        var periods = new List<PrecipitationPeriod>();

        foreach (var hour in hours.OrderBy(hour => hour.Start))
        {
            if (GetKind(hour) is not { } kind)
            {
                continue;
            }

            if (periods.LastOrDefault() is { } last && last.Kind == kind && last.EndsAt == hour.Start)
            {
                periods[^1] = last with
                {
                    EndsAt = hour.End,
                    Probability = Max(last.Probability, hour.Probability),
                };
            }
            else
            {
                periods.Add(new PrecipitationPeriod(kind, hour.Start, hour.End, hour.Probability));
            }
        }

        return periods;
    }

    private static PrecipitationKind? GetKind(HourlyPrecipitation hour) =>
        hour.Snow >= MinimumAmount ? PrecipitationKind.Snow
        : hour.Rain >= MinimumAmount ? PrecipitationKind.Rain
        : null;

    private static int? Max(int? first, int? second) =>
        first is null || second > first ? second : first;
}
