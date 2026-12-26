using Fellakte.Domain.Weather;

namespace Fellakte.Application.Weather;

public interface IWeatherService
{
    /// <exception cref="WeatherUnavailableException">The weather provider gives no usable answer.</exception>
    Task<WeatherReport> GetReportAsync(Coordinates coordinates, CancellationToken cancellationToken);
}
