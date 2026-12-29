using Fellakte.Domain.Common;

namespace Fellakte.Application.Weather;

public interface IPlaceService
{
    /// <summary>Finds places by name or postal code. The list is empty if there are none.</summary>
    /// <exception cref="ValidationException">The name is missing, too short or too long.</exception>
    /// <exception cref="WeatherUnavailableException">The provider gives no usable answer.</exception>
    Task<IReadOnlyList<Place>> SearchAsync(string? name, CancellationToken cancellationToken);
}
