namespace Fellakte.Application.Common;

internal static class TimeProviderExtensions
{
    /// <summary>The current day in the time zone of the application, not in UTC.</summary>
    public static DateOnly GetToday(this TimeProvider clock) =>
        DateOnly.FromDateTime(clock.GetLocalNow().DateTime);
}
