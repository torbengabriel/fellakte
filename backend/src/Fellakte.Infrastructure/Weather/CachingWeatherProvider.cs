using Fellakte.Application.Weather;
using Fellakte.Domain.Weather;
using Microsoft.Extensions.Caching.Memory;

namespace Fellakte.Infrastructure.Weather;

/// <summary>Remembers forecasts for a while, so that opening the app often does not cause extra requests.</summary>
internal sealed class CachingWeatherProvider(IWeatherProvider inner, IMemoryCache cache) : IWeatherProvider
{
    private static readonly TimeSpan Lifetime = TimeSpan.FromMinutes(15);

    public async Task<WeatherForecast> GetForecastAsync(
        Coordinates coordinates, CancellationToken cancellationToken)
    {
        if (cache.TryGetValue(coordinates, out WeatherForecast? cached))
        {
            return cached!;
        }

        var forecast = await inner.GetForecastAsync(coordinates, cancellationToken);
        return cache.Set(coordinates, forecast, Lifetime);
    }
}
