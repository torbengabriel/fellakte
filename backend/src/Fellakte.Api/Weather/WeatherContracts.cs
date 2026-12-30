using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;

namespace Fellakte.Api.Weather;

public sealed record WeatherResponse(
    double Temperature,
    double ApparentTemperature,
    WeatherCondition Condition,
    bool IsDay,
    double WindSpeed,
    double WindDirection,
    IReadOnlyList<PrecipitationPeriod> Precipitation,
    IReadOnlyList<HourlyWeather> Hours,
    IReadOnlyList<DailyWeather> Days)
{
    public static WeatherResponse From(WeatherReport report) =>
        new(report.Current.Temperature, report.Current.ApparentTemperature, report.Current.Condition,
            report.Current.IsDay, report.Current.WindSpeed, report.Current.WindDirection,
            report.Precipitation, report.Hours, report.Days);
}
