using System.Net.Http.Json;

namespace Fellakte.IntegrationTests;

internal static class HttpClientExtensions
{
    /// <summary>Creates a resource and returns its address.</summary>
    public static async Task<Uri> CreateAsync(this HttpClient client, string url, object body)
    {
        var response = await client.PostAsJsonAsync(url, body, TestContext.Current.CancellationToken);
        response.EnsureSuccessStatusCode();
        return response.Headers.Location!;
    }
}
