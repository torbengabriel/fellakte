using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests.Pets;

public class PetApiTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Health_check_includes_the_database()
    {
        Assert.Equal("Healthy", await _client.GetStringAsync("/health", Token));
    }

    [Fact]
    public async Task Created_pet_can_be_read_back()
    {
        var response = await _client.PostAsJsonAsync("/api/pets", new
        {
            name = "Peppy",
            species = "dog",
            breed = "Dackel",
            dateOfBirth = "2021-05-14",
            chipNumber = "276098101234567",
        }, Token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        var pet = await ReadAsync(await _client.GetAsync(response.Headers.Location, Token));
        Assert.Equal("Peppy", (string?)pet["name"]);
        Assert.Equal("dog", (string?)pet["species"]);
        Assert.Equal("Dackel", (string?)pet["breed"]);
        Assert.Equal("2021-05-14", (string?)pet["dateOfBirth"]);
        Assert.Equal("276098101234567", (string?)pet["chipNumber"]);
    }

    [Fact]
    public async Task Update_is_stored()
    {
        var url = await CreateAsync("Spike", "dog");

        var response = await _client.PutAsJsonAsync(
            url, new { name = "Spike", species = "reptile", breed = "Bartagame" }, Token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var pet = await ReadAsync(await _client.GetAsync(url, Token));
        Assert.Equal("reptile", (string?)pet["species"]);
        Assert.Equal("Bartagame", (string?)pet["breed"]);
    }

    [Fact]
    public async Task Deleted_pet_is_gone()
    {
        var url = await CreateAsync("Rio", "bird");

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(url, Token)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task List_is_sorted_by_name_in_german_order()
    {
        string[] sorted = ["sort-anton", "sort-Ömer", "sort-Oskar", "sort-paul", "sort-Zora"];
        foreach (var name in sorted.Reverse())
        {
            await CreateAsync(name, "cat");
        }

        var pets = await _client.GetFromJsonAsync<JsonArray>("/api/pets", Token);

        var names = pets!.Select(pet => (string)pet!["name"]!).Where(name => name.StartsWith("sort-"));
        Assert.Equal(sorted, names);
    }

    [Fact]
    public async Task Invalid_pet_is_rejected_with_an_error_per_field()
    {
        var response = await _client.PostAsJsonAsync("/api/pets", new { name = "", chipNumber = "1" }, Token);

        var errors = (await ReadAsync(response, HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["name", "species", "chipNumber"], errors.Select(error => error.Key));
    }

    [Fact]
    public async Task Unknown_species_is_rejected()
    {
        var response = await _client.PostAsJsonAsync("/api/pets", new { name = "Fuchur", species = "dragon" }, Token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Unknown_pet_is_not_found()
    {
        var url = $"/api/pets/{Guid.NewGuid()}";

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.PutAsJsonAsync(url, new { name = "Nobody", species = "cat" }, Token)).StatusCode);
    }

    private async Task<Uri> CreateAsync(string name, string species)
    {
        var response = await _client.PostAsJsonAsync("/api/pets", new { name, species }, Token);
        response.EnsureSuccessStatusCode();
        return response.Headers.Location!;
    }

    private static async Task<JsonObject> ReadAsync(
        HttpResponseMessage response, HttpStatusCode expected = HttpStatusCode.OK)
    {
        Assert.Equal(expected, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<JsonObject>(Token))!;
    }
}
