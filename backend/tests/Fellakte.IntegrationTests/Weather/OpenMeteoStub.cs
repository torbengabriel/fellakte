using System.Collections.Concurrent;
using System.Net;
using System.Text;

namespace Fellakte.IntegrationTests.Weather;

/// <summary>Stands in for Open-Meteo, so that the tests need no internet. The latitude or name selects the answer.</summary>
public sealed class OpenMeteoStub : HttpMessageHandler
{
    public const string BrokenLatitude = "1";
    public const string IncompleteLatitude = "2";
    public const string UnknownPlace = "Nirgendwo";
    public const string BrokenPlace = "Kaputt";

    public ConcurrentQueue<Uri> Requests { get; } = new();

    protected override Task<HttpResponseMessage> SendAsync(
        HttpRequestMessage request, CancellationToken cancellationToken)
    {
        Requests.Enqueue(request.RequestUri!);

        var query = request.RequestUri!.Query;
        if (query.Contains($"latitude={BrokenLatitude}&") || query.Contains($"name={BrokenPlace}&"))
        {
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.InternalServerError));
        }

        var isEmpty = query.Contains($"latitude={IncompleteLatitude}&") || query.Contains($"name={UnknownPlace}&");
        var isPlaceSearch = request.RequestUri.Host.StartsWith("geocoding-api.");
        var json = isEmpty ? "{}" : isPlaceSearch ? Places : Forecast;
        return Task.FromResult(new HttpResponseMessage
        {
            Content = new StringContent(json, Encoding.UTF8, "application/json"),
        });
    }

    private const string Places = """
        {
          "results": [
            { "id": 2886242, "name": "Köln", "latitude": 50.93333, "longitude": 6.95, "country_code": "DE",
              "country": "Deutschland", "admin1": "Nordrhein-Westfalen", "population": 963395 },
            { "id": 1, "name": "Kölln", "latitude": 53.0, "longitude": 9.0 }
          ]
        }
        """;

    // From June 15, 2026, 22:00 UTC, which is midnight in Berlin. The test clock says 22:30 UTC.
    private const string Forecast = """
        {
          "latitude": 50.94,
          "longitude": 6.96,
          "utc_offset_seconds": 7200,
          "current": {
            "time": 1781562600, "interval": 900, "temperature_2m": 14.3, "apparent_temperature": 12.8,
            "weather_code": 3, "is_day": 0, "wind_speed_10m": 21.4, "wind_direction_10m": 225
          },
          "hourly": {
            "time": [1781560800, 1781564400, 1781568000, 1781571600, 1781575200],
            "temperature_2m": [14.4, 14.0, 13.5, 13.1, null],
            "weather_code": [3, 3, 61, 80, null],
            "is_day": [0, 0, 0, 0, null],
            "rain": [5.0, 0.0, 0.3, 0.0, 0.0],
            "showers": [0.0, 0.0, 0.0, 1.2, 0.0],
            "snowfall": [0.0, 0.0, 0.0, 0.0, null],
            "precipitation_probability": [90, 5, 45, 70, null]
          },
          "daily": {
            "time": [1781560800, 1781647200],
            "weather_code": [80, 0],
            "temperature_2m_max": [19.6, 23.1],
            "temperature_2m_min": [12.9, 11.0],
            "precipitation_sum": [6.2, 0.0],
            "precipitation_probability_max": [100, null],
            "sunrise": [1781579820, 0],
            "sunset": [1781639160, 0]
          }
        }
        """;
}
