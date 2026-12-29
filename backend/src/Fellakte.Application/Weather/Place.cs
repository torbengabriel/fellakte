namespace Fellakte.Application.Weather;

/// <param name="Region">State or similar, to tell places with the same name apart.</param>
public sealed record Place(string Name, string? Region, string? Country, double Latitude, double Longitude);
