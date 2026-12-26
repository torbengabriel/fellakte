namespace Fellakte.IntegrationTests;

public class CorsTests(ApiFactory factory)
{
    [Theory]
    [InlineData("http://localhost:51234", true)]
    [InlineData("https://example.com", false)]
    public async Task Only_apps_on_this_computer_may_call_the_api_from_a_browser(string origin, bool allowed)
    {
        var request = new HttpRequestMessage(HttpMethod.Options, "/api/pets");
        request.Headers.Add("Origin", origin);
        request.Headers.Add("Access-Control-Request-Method", "POST");

        var response = await factory.CreateClient().SendAsync(request, TestContext.Current.CancellationToken);

        Assert.Equal(allowed, response.Headers.Contains("Access-Control-Allow-Origin"));
    }
}
