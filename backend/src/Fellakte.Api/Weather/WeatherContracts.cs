using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;

namespace Fellakte.Api.Weather;

public sealed record WeatherResponse(
    double Temperature,
    WeatherCondition Condition,
    bool IsDay,
    IReadOnlyList<PrecipitationPeriod> Precipitation)
{
    public static WeatherResponse From(WeatherReport report) =>
        new(report.Current.Temperature, report.Current.Condition, report.Current.IsDay, report.Precipitation);
}
