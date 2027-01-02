namespace Fellakte.IntegrationTests;

public class OpenApiTests(ApiFactory factory)
{
    [Fact]
    public async Task The_description_matches_the_api()
    {
        var response = await factory.CreateClient()
            .GetAsync("/openapi/v1.json", TestContext.Current.CancellationToken);

        var description = await response.ReadJsonAsync();
        Assert.NotNull(description["paths"]?["/api/pets"]?["get"]);

        var medication = description["components"]!["schemas"]!["MedicationRequest"]!;
        Assert.DoesNotContain("endsOn", medication["required"]!.AsArray().Select(name => name!.ToString()));
        Assert.NotNull(medication["properties"]!["times"]!["items"]?["pattern"]);
    }

    [Fact]
    public async Task Swagger_ui_is_available()
    {
        var response = await factory.CreateClient()
            .GetAsync("/swagger/index.html", TestContext.Current.CancellationToken);

        response.EnsureSuccessStatusCode();
    }
}
