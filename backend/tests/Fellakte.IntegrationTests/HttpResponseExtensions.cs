using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests;

internal static class HttpResponseExtensions
{
    /// <summary>Checks the status code and returns the JSON object in the response.</summary>
    public static async Task<JsonObject> ReadJsonAsync(
        this HttpResponseMessage response, HttpStatusCode expected = HttpStatusCode.OK)
    {
        Assert.Equal(expected, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<JsonObject>(TestContext.Current.CancellationToken))!;
    }
}
