namespace Fellakte.Application.Weather;

public interface IPlaceProvider
{
    /// <exception cref="WeatherUnavailableException">The provider cannot be reached or gives no usable answer.</exception>
    Task<IReadOnlyList<Place>> SearchAsync(string name, CancellationToken cancellationToken);
}
