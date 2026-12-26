namespace Fellakte.IntegrationTests;

/// <summary>Half past midnight on June 16 in Berlin, while it is still June 15 in UTC.</summary>
internal sealed class FixedClock : TimeProvider
{
    public override TimeZoneInfo LocalTimeZone { get; } = TimeZoneInfo.FindSystemTimeZoneById("Europe/Berlin");

    public override DateTimeOffset GetUtcNow() => new(2026, 6, 15, 22, 30, 0, TimeSpan.Zero);
}
