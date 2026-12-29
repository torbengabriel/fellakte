using System.Text.Json.Serialization;
using Fellakte.Application.Weather;

namespace Fellakte.Infrastructure.Weather;

/// <summary>Finds places with https://open-meteo.com/en/docs/geocoding-api.</summary>
internal sealed class OpenMeteoPlaceProvider(HttpClient http) : IPlaceProvider
{
    private const int MaxResults = 10;

    public Task<IReadOnlyList<Place>> SearchAsync(string name, CancellationToken cancellationToken) =>
        http.GetAsync<Response, IReadOnlyList<Place>>(
            $"v1/search?name={Uri.EscapeDataString(name)}&count={MaxResults}&language=de&format=json",
            response => [.. (response.Results ?? []).Select(ToPlace)],
            cancellationToken);

    private static Place ToPlace(Result result) =>
        new(result.Name, result.Region, result.Country, result.Latitude, result.Longitude);

    // Empty fields are left out of the answer, possibly also the list itself.
    private sealed record Response(Result[]? Results);

    private sealed record Result(
        [property: JsonRequired] string Name,
        [property: JsonRequired] double Latitude,
        [property: JsonRequired] double Longitude,
        string? Country,
        [property: JsonPropertyName("admin1")] string? Region);
}
