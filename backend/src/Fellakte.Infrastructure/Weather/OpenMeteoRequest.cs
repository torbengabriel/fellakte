using System.Net.Http.Json;
using System.Text.Json;
using Fellakte.Application.Weather;

namespace Fellakte.Infrastructure.Weather;

internal static class OpenMeteoRequest
{
    /// <summary>Loads JSON and converts it. Everything that goes wrong becomes one kind of exception.</summary>
    /// <exception cref="WeatherUnavailableException">There is no usable answer.</exception>
    public static async Task<TResult> GetAsync<TResponse, TResult>(
        this HttpClient http, string url, Func<TResponse, TResult> convert, CancellationToken cancellationToken)
    {
        try
        {
            var response = await http.GetFromJsonAsync<TResponse>(url, cancellationToken)
                ?? throw new JsonException("The answer is empty.");
            return convert(response);
        }
        catch (Exception exception) when (
            exception is HttpRequestException or JsonException
            // A timeout of the HTTP client, not a caller who gave up.
            || (exception is OperationCanceledException && !cancellationToken.IsCancellationRequested))
        {
            throw new WeatherUnavailableException(exception);
        }
    }
}
