using Fellakte.Domain.Common;

namespace Fellakte.Domain.Weather;

/// <summary>A place, accurate to about one kilometer. That is enough for the weather and protects privacy.</summary>
public sealed record Coordinates
{
    private const int Decimals = 2;

    private Coordinates(double latitude, double longitude)
    {
        Latitude = latitude;
        Longitude = longitude;
    }

    public double Latitude { get; }
    public double Longitude { get; }

    /// <exception cref="ValidationException">A value is missing or out of range.</exception>
    public static Coordinates Create(double? latitude, double? longitude)
    {
        var errors = new ValidationErrors();

        if (latitude is not (>= -90 and <= 90))
        {
            errors.Add("latitude", "Latitude must be between -90 and 90.");
        }

        if (longitude is not (>= -180 and <= 180))
        {
            errors.Add("longitude", "Longitude must be between -180 and 180.");
        }

        errors.ThrowIfAny();

        return new Coordinates(Math.Round(latitude!.Value, Decimals), Math.Round(longitude!.Value, Decimals));
    }
}
