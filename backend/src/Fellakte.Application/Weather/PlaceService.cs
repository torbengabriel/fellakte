using Fellakte.Domain.Common;

namespace Fellakte.Application.Weather;

public sealed class PlaceService(IPlaceProvider provider) : IPlaceService
{
    private const int MinNameLength = 2;
    private const int MaxNameLength = 100;

    public Task<IReadOnlyList<Place>> SearchAsync(string? name, CancellationToken cancellationToken)
    {
        var trimmed = name?.Trim() ?? string.Empty;

        if (trimmed.Length is < MinNameLength or > MaxNameLength)
        {
            throw new ValidationException(new Dictionary<string, string[]>
            {
                ["name"] = [$"Name must have between {MinNameLength} and {MaxNameLength} characters."],
            });
        }

        return provider.SearchAsync(trimmed, cancellationToken);
    }
}
