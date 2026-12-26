namespace Fellakte.Application.Reminders;

public interface IReminderService
{
    Task<DailyReminders> GetTodayAsync(CancellationToken cancellationToken);
}
