using Fellakte.Domain.Common;
using Microsoft.AspNetCore.Diagnostics;

namespace Fellakte.Api.ErrorHandling;

/// <summary>Turns domain validation errors into a 400 response with one entry per field.</summary>
public sealed class ValidationExceptionHandler : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext context, Exception exception, CancellationToken cancellationToken)
    {
        if (exception is not ValidationException validation)
        {
            return false;
        }

        await TypedResults.ValidationProblem(validation.Errors).ExecuteAsync(context);
        return true;
    }
}
