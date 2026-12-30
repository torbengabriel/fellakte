using System.Net;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests.Weather;

public class WeatherApiTests(ApiFactory factory)
{
    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Shows_current_weather_and_coming_rain()
    {
        var weather = await (await GetAsync("50.94", "6.96")).ReadJsonAsync();

        Assert.Equal(14.3, (double?)weather["temperature"]);
        Assert.Equal("cloudy", (string?)weather["condition"]);
        Assert.False((bool?)weather["isDay"]);

        // The value for 00:00 UTC is the rain that falls from 23:00 on.
        var rain = Assert.Single(weather["precipitation"]!.AsArray())!;
        Assert.Equal("rain", (string?)rain["kind"]);
        Assert.Equal(new DateTimeOffset(2026, 6, 15, 23, 0, 0, TimeSpan.Zero), (DateTimeOffset?)rain["startsAt"]);
        Assert.Equal(new DateTimeOffset(2026, 6, 16, 1, 0, 0, TimeSpan.Zero), (DateTimeOffset?)rain["endsAt"]);
        Assert.Equal(70, (int?)rain["probability"]);
    }

    [Fact]
    public async Task Shows_details_for_hours_and_days()
    {
        var weather = await (await GetAsync("51.48", "7.22")).ReadJsonAsync();

        Assert.Equal(12.8, (double?)weather["apparentTemperature"]);
        Assert.Equal(21.4, (double?)weather["windSpeed"]);
        Assert.Equal(225, (double?)weather["windDirection"]);

        var hours = weather["hours"]!.AsArray();
        Assert.Equal([14.0, 13.5, 13.1], hours.Select(hour => (double)hour!["temperature"]!));
        Assert.Equal(new DateTimeOffset(2026, 6, 15, 23, 0, 0, TimeSpan.Zero), (DateTimeOffset?)hours[0]!["time"]);
        Assert.Equal("rain", (string?)hours[1]!["condition"]);

        var days = weather["days"]!.AsArray();
        Assert.Equal(["2026-06-16", "2026-06-17"], days.Select(day => (string)day!["date"]!));
        Assert.Equal(19.6, (double?)days[0]!["maxTemperature"]);
        Assert.Equal(12.9, (double?)days[0]!["minTemperature"]);
        Assert.Equal(6.2, (double?)days[0]!["precipitation"]);
        Assert.Equal(100, (int?)days[0]!["precipitationProbability"]);
        Assert.Equal(new DateTimeOffset(2026, 6, 16, 3, 17, 0, TimeSpan.Zero), (DateTimeOffset?)days[0]!["sunrise"]);
        Assert.Null(days[1]!["sunrise"]);
    }

    [Fact]
    public async Task Forecast_is_cached_per_place()
    {
        await GetAsync("48.137154", "11.576124");
        await GetAsync("48.139", "11.58");
        await GetAsync("-33.87", "151.21");

        var queries = factory.OpenMeteo.Requests.Select(request => request.Query).ToArray();
        Assert.Single(queries, query => query.StartsWith("?latitude=48.14&longitude=11.58&"));
        Assert.Single(queries, query => query.StartsWith("?latitude=-33.87&longitude=151.21&"));
    }

    [Theory]
    [InlineData(OpenMeteoStub.BrokenLatitude)]
    [InlineData(OpenMeteoStub.IncompleteLatitude)]
    public async Task Failing_provider_gives_service_unavailable(string latitude)
    {
        Assert.Equal(HttpStatusCode.ServiceUnavailable, (await GetAsync(latitude, "6.96")).StatusCode);
    }

    [Fact]
    public async Task Place_is_required()
    {
        var response = await _client.GetAsync("/api/weather", Token);

        var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["latitude", "longitude"], errors.Select(error => error.Key));
    }

    private Task<HttpResponseMessage> GetAsync(string latitude, string longitude) =>
        _client.GetAsync($"/api/weather?latitude={latitude}&longitude={longitude}", Token);
}
