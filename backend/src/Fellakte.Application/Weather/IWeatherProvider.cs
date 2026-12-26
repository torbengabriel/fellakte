using Fellakte.Domain.Weather;

namespace Fellakte.Application.Weather;

public interface IWeatherProvider
{
    /// <exception cref="WeatherUnavailableException">The provider cannot be reached or gives no usable answer.</exception>
    Task<WeatherForecast> GetForecastAsync(Coordinates coordinates, CancellationToken cancellationToken);
}
