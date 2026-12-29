using Fellakte.Application.Weather;
using Fellakte.Domain.Common;

namespace Fellakte.UnitTests.Weather;

public class PlaceServiceTests
{
    private readonly EchoProvider _provider = new();

    [Fact]
    public async Task Name_is_trimmed()
    {
        await new PlaceService(_provider).SearchAsync(" Köln ", TestContext.Current.CancellationToken);

        Assert.Equal("Köln", _provider.Name);
    }

    [Theory]
    [InlineData(null)]
    [InlineData(" K ")]
    public async Task Too_short_name_is_rejected_without_a_request(string? name)
    {
        var exception = await Assert.ThrowsAsync<ValidationException>(
            () => new PlaceService(_provider).SearchAsync(name, TestContext.Current.CancellationToken));

        Assert.Equal(["name"], exception.Errors.Keys);
        Assert.Null(_provider.Name);
    }

    private sealed class EchoProvider : IPlaceProvider
    {
        public string? Name { get; private set; }

        public Task<IReadOnlyList<Place>> SearchAsync(string name, CancellationToken cancellationToken)
        {
            Name = name;
            return Task.FromResult<IReadOnlyList<Place>>([]);
        }
    }
}
