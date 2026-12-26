namespace Fellakte.Application.Weather;

public sealed class WeatherUnavailableException(Exception innerException)
    : Exception("The weather service is currently unavailable.", innerException);
