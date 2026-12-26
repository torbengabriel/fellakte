using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Weather;

public static class WeatherEndpoints
{
    public static IEndpointRouteBuilder MapWeatherEndpoints(this IEndpointRouteBuilder routes)
    {
        routes.MapGet("/api/weather", GetAsync).WithTags("Weather");
        return routes;
    }

    private static async Task<Ok<WeatherResponse>> GetAsync(
        double? latitude, double? longitude, IWeatherService weather, CancellationToken cancellationToken)
    {
        var report = await weather.GetReportAsync(Coordinates.Create(latitude, longitude), cancellationToken);
        return TypedResults.Ok(WeatherResponse.From(report));
    }
}
