using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;

namespace Fellakte.UnitTests.Weather;

public class WeatherServiceTests
{
    private static readonly DateTimeOffset Now = new(2026, 6, 15, 13, 20, 0, TimeSpan.Zero);

    [Fact]
    public async Task Dry_hours_give_no_periods()
    {
        Assert.Empty(await GetPeriodsAsync(Hour(13), Hour(14), Hour(15, rain: 0.05)));
    }

    [Fact]
    public async Task Consecutive_hours_are_joined()
    {
        var periods = await GetPeriodsAsync(
            Hour(14), Hour(15, rain: 0.5, probability: 40), Hour(16, rain: 2, probability: 80), Hour(17));

        Assert.Equal([new PrecipitationPeriod(PrecipitationKind.Rain, At(15), At(17), 80)], periods);
    }

    [Fact]
    public async Task A_dry_hour_separates_two_periods()
    {
        var periods = await GetPeriodsAsync(Hour(14, rain: 1), Hour(15), Hour(16, rain: 1));

        Assert.Equal([At(14), At(16)], periods.Select(period => period.StartsAt));
    }

    [Fact]
    public async Task Rain_that_turns_into_snow_gives_two_periods()
    {
        var periods = await GetPeriodsAsync(Hour(14, rain: 1), Hour(15, rain: 0.2, snow: 0.5), Hour(16, snow: 1));

        Assert.Equal(
            [
                new PrecipitationPeriod(PrecipitationKind.Rain, At(14), At(15), null),
                new PrecipitationPeriod(PrecipitationKind.Snow, At(15), At(17), null),
            ],
            periods);
    }

    [Fact]
    public async Task Past_hours_are_ignored_but_the_current_hour_counts()
    {
        var periods = await GetPeriodsAsync(Hour(12, rain: 1), Hour(13, rain: 1));

        Assert.Equal([new PrecipitationPeriod(PrecipitationKind.Rain, At(13), At(14), null)], periods);
    }

    [Fact]
    public async Task Only_the_hours_ahead_are_reported()
    {
        HourlyWeather[] hours =
        [
            .. Enumerable.Range(0, 48).Select(i => new HourlyWeather(At(0).AddHours(i), i, WeatherCondition.Clear, true)),
        ];

        var report = await GetReportAsync(new WeatherForecast(Current, [], hours, []));

        Assert.Equal(At(14), report.Hours[0].Time);
        Assert.Equal(24, report.Hours.Count);
    }

    private static readonly CurrentWeather Current = new(20, 19, WeatherCondition.Clear, true, 10, 90);

    private static DateTimeOffset At(int hour) => new(2026, 6, 15, hour, 0, 0, TimeSpan.Zero);

    private static HourlyPrecipitation Hour(int hour, double rain = 0, double snow = 0, int? probability = null) =>
        new(At(hour), rain, snow, probability);

    private static async Task<IReadOnlyList<PrecipitationPeriod>> GetPeriodsAsync(params HourlyPrecipitation[] hours) =>
        (await GetReportAsync(new WeatherForecast(Current, hours, [], []))).Precipitation;

    private static Task<WeatherReport> GetReportAsync(WeatherForecast forecast) =>
        new WeatherService(new StubProvider(forecast), new FixedClock()).GetReportAsync(
            Coordinates.Create(50.94, 6.96), TestContext.Current.CancellationToken);

    private sealed class StubProvider(WeatherForecast forecast) : IWeatherProvider
    {
        public Task<WeatherForecast> GetForecastAsync(
            Coordinates coordinates, CancellationToken cancellationToken) => Task.FromResult(forecast);
    }

    private sealed class FixedClock : TimeProvider
    {
        public override DateTimeOffset GetUtcNow() => Now;
    }
}
