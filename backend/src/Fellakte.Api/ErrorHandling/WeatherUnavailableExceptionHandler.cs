using Fellakte.Application.Weather;
using Microsoft.AspNetCore.Diagnostics;

namespace Fellakte.Api.ErrorHandling;

/// <summary>Answers with 503 if the external weather service fails. The rest of the API keeps working.</summary>
public sealed class WeatherUnavailableExceptionHandler : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext context, Exception exception, CancellationToken cancellationToken)
    {
        if (exception is not WeatherUnavailableException)
        {
            return false;
        }

        await TypedResults
            .Problem(exception.Message, statusCode: StatusCodes.Status503ServiceUnavailable)
            .ExecuteAsync(context);
        return true;
    }
}
