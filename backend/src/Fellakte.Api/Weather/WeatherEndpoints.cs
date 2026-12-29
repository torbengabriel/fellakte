using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Weather;

public static class WeatherEndpoints
{
    public static IEndpointRouteBuilder MapWeatherEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes.MapGroup("/api/weather").WithTags("Weather");

        group.MapGet("/", GetAsync);
        group.MapGet("/places", SearchPlacesAsync);

        return routes;
    }

    private static async Task<Ok<WeatherResponse>> GetAsync(
        double? latitude, double? longitude, IWeatherService weather, CancellationToken cancellationToken)
    {
        var report = await weather.GetReportAsync(Coordinates.Create(latitude, longitude), cancellationToken);
        return TypedResults.Ok(WeatherResponse.From(report));
    }

    private static async Task<Ok<IReadOnlyList<Place>>> SearchPlacesAsync(
        string? name, IPlaceService places, CancellationToken cancellationToken) =>
        TypedResults.Ok(await places.SearchAsync(name, cancellationToken));
}
