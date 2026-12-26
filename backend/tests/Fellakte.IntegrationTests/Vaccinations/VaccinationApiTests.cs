using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests.Vaccinations;

public class VaccinationApiTests(ApiFactory factory)
{
    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Created_vaccination_can_be_read_back()
    {
        var pet = await CreatePetAsync();

        var response = await _client.PostAsJsonAsync($"{pet}/vaccinations", new
        {
            vaccine = "Tollwut",
            vaccinatedOn = "2026-03-01",
            validUntil = "2029-03-01",
            veterinarian = "Dr. Sommer",
            batchNumber = "A123B",
        }, Token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var vaccination = await (await _client.GetAsync(response.Headers.Location, Token)).ReadJsonAsync();
        Assert.Equal("Tollwut", (string?)vaccination["vaccine"]);
        Assert.Equal("2026-03-01", (string?)vaccination["vaccinatedOn"]);
        Assert.Equal("2029-03-01", (string?)vaccination["validUntil"]);
        Assert.Equal("Dr. Sommer", (string?)vaccination["veterinarian"]);
        Assert.Equal("A123B", (string?)vaccination["batchNumber"]);
    }

    [Fact]
    public async Task List_shows_only_the_vaccinations_of_the_pet_newest_first()
    {
        var pet = await CreatePetAsync();
        await CreateVaccinationAsync(pet, "Staupe", "2024-05-01");
        await CreateVaccinationAsync(pet, "Tollwut", "2026-05-01");
        await CreateVaccinationAsync(pet, "Parvovirose", "2025-05-01");
        await CreateVaccinationAsync(await CreatePetAsync(), "Leptospirose", "2026-01-01");

        var vaccinations = await _client.GetFromJsonAsync<JsonArray>($"{pet}/vaccinations", Token);

        Assert.Equal(["Tollwut", "Parvovirose", "Staupe"], vaccinations!.Select(item => (string)item!["vaccine"]!));
    }

    [Fact]
    public async Task Update_is_stored()
    {
        var url = await CreateVaccinationAsync(await CreatePetAsync(), "Tollwut", "2026-05-01");

        var response = await _client.PutAsJsonAsync(
            url, new { vaccine = "Tollwut", vaccinatedOn = "2026-05-02", validUntil = "2027-05-02" }, Token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var vaccination = await (await _client.GetAsync(url, Token)).ReadJsonAsync();
        Assert.Equal("2026-05-02", (string?)vaccination["vaccinatedOn"]);
        Assert.Equal("2027-05-02", (string?)vaccination["validUntil"]);
    }

    [Fact]
    public async Task Deleted_vaccination_is_gone()
    {
        var url = await CreateVaccinationAsync(await CreatePetAsync(), "Tollwut", "2026-05-01");

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(url, Token)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task Pet_can_be_deleted_together_with_its_vaccinations()
    {
        var pet = await CreatePetAsync();
        var url = await CreateVaccinationAsync(pet, "Tollwut", "2026-05-01");

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(pet, Token)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task Vaccination_is_not_reachable_through_another_pet()
    {
        var url = await CreateVaccinationAsync(await CreatePetAsync(), "Tollwut", "2026-05-01");
        var otherPet = await CreatePetAsync();
        var wrongUrl = $"{otherPet}/vaccinations/{url.ToString().Split('/')[^1]}";

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(wrongUrl, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync(wrongUrl, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await _client.GetAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task Unknown_pet_is_not_found()
    {
        var url = $"/api/pets/{Guid.NewGuid()}/vaccinations";

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.PostAsJsonAsync(
                url, new { vaccine = "Tollwut", vaccinatedOn = "2026-05-01" }, Token)).StatusCode);
    }

    [Fact]
    public async Task Invalid_vaccination_is_rejected_with_an_error_per_field()
    {
        var response = await _client.PostAsJsonAsync(
            $"{await CreatePetAsync()}/vaccinations",
            new { vaccine = "", vaccinatedOn = "2026-05-01", validUntil = "2026-04-01" }, Token);

        var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["vaccine", "validUntil"], errors.Select(error => error.Key));
    }

    private Task<Uri> CreatePetAsync() => CreateAsync("/api/pets", new { name = "Peppy", species = "dog" });

    private Task<Uri> CreateVaccinationAsync(Uri pet, string vaccine, string vaccinatedOn) =>
        CreateAsync($"{pet}/vaccinations", new { vaccine, vaccinatedOn });

    private async Task<Uri> CreateAsync(string url, object body)
    {
        var response = await _client.PostAsJsonAsync(url, body, Token);
        response.EnsureSuccessStatusCode();
        return response.Headers.Location!;
    }
}
