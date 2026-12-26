using Fellakte.Domain.Common;
using Fellakte.Domain.Weather;

namespace Fellakte.UnitTests.Weather;

public class CoordinatesTests
{
    [Fact]
    public void Are_rounded_to_protect_privacy()
    {
        var coordinates = Coordinates.Create(50.941278, 6.958281);

        Assert.Equal(50.94, coordinates.Latitude);
        Assert.Equal(6.96, coordinates.Longitude);
    }

    [Theory]
    [InlineData(null, null)]
    [InlineData(90.1, 180.1)]
    [InlineData(-90.1, -180.1)]
    [InlineData(double.NaN, double.NaN)]
    public void Must_be_given_and_in_range(double? latitude, double? longitude)
    {
        var exception = Assert.Throws<ValidationException>(() => Coordinates.Create(latitude, longitude));

        Assert.Equal(["latitude", "longitude"], exception.Errors.Keys);
    }
}
