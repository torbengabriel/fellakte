using Fellakte.Application.Reminders;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Reminders;

public static class ReminderEndpoints
{
    public static IEndpointRouteBuilder MapReminderEndpoints(this IEndpointRouteBuilder routes)
    {
        routes.MapGet("/api/reminders", GetTodayAsync).WithTags("Reminders");
        return routes;
    }

    private static async Task<Ok<DailyRemindersResponse>> GetTodayAsync(
        IReminderService reminders, CancellationToken cancellationToken) =>
        TypedResults.Ok(DailyRemindersResponse.From(await reminders.GetTodayAsync(cancellationToken)));
}
