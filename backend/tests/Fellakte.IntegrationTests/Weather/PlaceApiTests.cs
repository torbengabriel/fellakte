using System.Net;
using System.Net.Http.Json;
using Fellakte.Application.Weather;

namespace Fellakte.IntegrationTests.Weather;

public class PlaceApiTests(ApiFactory factory)
{
    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Finds_places_with_what_tells_them_apart()
    {
        var places = await _client.GetFromJsonAsync<Place[]>("/api/weather/places?name=K%C3%B6ln%20%26%20Bonn", Token);

        Assert.Equal(
            [
                new Place("Köln", "Nordrhein-Westfalen", "Deutschland", 50.93333, 6.95),
                new Place("Kölln", null, null, 53, 9),
            ],
            places!);
        Assert.Contains(
            factory.OpenMeteo.Requests,
            request => request.AbsoluteUri.StartsWith(
                "https://geocoding-api.open-meteo.com/v1/search?name=K%C3%B6ln%20%26%20Bonn&"));
    }

    [Fact]
    public async Task Unknown_place_gives_an_empty_list()
    {
        var places = await _client.GetFromJsonAsync<Place[]>(
            $"/api/weather/places?name={OpenMeteoStub.UnknownPlace}", Token);

        Assert.Empty(places!);
    }

    [Theory]
    [InlineData("", HttpStatusCode.BadRequest)]
    [InlineData($"?name={OpenMeteoStub.BrokenPlace}", HttpStatusCode.ServiceUnavailable)]
    public async Task Failures_have_the_right_status(string query, HttpStatusCode expected)
    {
        var response = await _client.GetAsync($"/api/weather/places{query}", Token);

        Assert.Equal(expected, response.StatusCode);
    }
}
