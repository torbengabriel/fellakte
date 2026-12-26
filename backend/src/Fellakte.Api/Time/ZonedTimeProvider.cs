namespace Fellakte.Api.Time;

/// <summary>System clock with a fixed time zone, because containers usually run in UTC.</summary>
public sealed class ZonedTimeProvider(TimeZoneInfo timeZone) : TimeProvider
{
    public override TimeZoneInfo LocalTimeZone { get; } = timeZone;
}
