using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests.Medications;

public class MedicationApiTests(ApiFactory factory)
{
    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Quarter_tablet_every_four_days_can_be_read_back()
    {
        var response = await _client.PostAsJsonAsync($"{await CreatePetAsync()}/medications", new
        {
            name = "Beispielmittel",
            form = "tablet",
            doseAmount = 0.25,
            doseUnit = "piece",
            intervalDays = 4,
            times = new[] { "20:30", "08:00" },
            startsOn = "2026-06-15",
            endsOn = "2026-07-15",
        }, Token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var medication = await (await _client.GetAsync(response.Headers.Location, Token)).ReadJsonAsync();
        Assert.Equal("Beispielmittel", (string?)medication["name"]);
        Assert.Equal("tablet", (string?)medication["form"]);
        Assert.Equal(0.25m, (decimal?)medication["doseAmount"]);
        Assert.Equal("piece", (string?)medication["doseUnit"]);
        Assert.Equal(4, (int?)medication["intervalDays"]);
        Assert.Equal(["08:00", "20:30"], medication["times"]!.AsArray().Select(time => (string)time!));
        Assert.Equal("2026-06-15", (string?)medication["startsOn"]);
        Assert.Equal("2026-07-15", (string?)medication["endsOn"]);
    }

    [Fact]
    public async Task List_shows_only_the_medications_of_the_pet_sorted_by_name()
    {
        var pet = await CreatePetAsync();
        await CreateMedicationAsync(pet, "Zeckenmittel");
        await CreateMedicationAsync(pet, "augentropfen");
        await CreateMedicationAsync(await CreatePetAsync(), "Wurmkur");

        var medications = await _client.GetFromJsonAsync<JsonArray>($"{pet}/medications", Token);

        Assert.Equal(["augentropfen", "Zeckenmittel"], medications!.Select(item => (string)item!["name"]!));
    }

    [Fact]
    public async Task Update_is_stored()
    {
        var url = await CreateMedicationAsync(await CreatePetAsync(), "Augentropfen");

        var response = await _client.PutAsJsonAsync(url, new
        {
            name = "Augentropfen",
            form = "drops",
            doseAmount = 3,
            doseUnit = "drop",
            intervalDays = 2,
            times = new[] { "07:15" },
            startsOn = "2026-06-15",
        }, Token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var medication = await (await _client.GetAsync(url, Token)).ReadJsonAsync();
        Assert.Equal(3m, (decimal?)medication["doseAmount"]);
        Assert.Equal(2, (int?)medication["intervalDays"]);
        Assert.Equal(["07:15"], medication["times"]!.AsArray().Select(time => (string)time!));
    }

    [Fact]
    public async Task Deleted_medication_is_gone()
    {
        var url = await CreateMedicationAsync(await CreatePetAsync(), "Wurmkur");

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(url, Token)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task Pet_can_be_deleted_together_with_its_medications()
    {
        var pet = await CreatePetAsync();
        var url = await CreateMedicationAsync(pet, "Wurmkur");

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(pet, Token)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task Unknown_pet_is_not_found()
    {
        var url = $"/api/pets/{Guid.NewGuid()}/medications";

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.PostAsJsonAsync(url, Medication("Wurmkur"), Token)).StatusCode);
    }

    [Fact]
    public async Task Invalid_medication_is_rejected_with_an_error_per_field()
    {
        var response = await _client.PostAsJsonAsync(
            $"{await CreatePetAsync()}/medications",
            new { name = "Wurmkur", form = "tablet", doseAmount = 0, doseUnit = "piece", startsOn = "2026-06-15" },
            Token);

        var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["doseAmount", "intervalDays"], errors.Select(error => error.Key));
    }

    [Theory]
    [InlineData("25:00")]
    [InlineData("8 Uhr")]
    [InlineData("08:00:30")]
    public async Task Invalid_time_is_rejected(string time)
    {
        var response = await _client.PostAsJsonAsync(
            $"{await CreatePetAsync()}/medications", new { name = "Wurmkur", times = new[] { time } }, Token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    private static object Medication(string name) =>
        new { name, form = "tablet", doseAmount = 1, doseUnit = "piece", intervalDays = 1, startsOn = "2026-06-15" };

    private Task<Uri> CreatePetAsync() => CreateAsync("/api/pets", new { name = "Peppy", species = "dog" });

    private Task<Uri> CreateMedicationAsync(Uri pet, string name) =>
        CreateAsync($"{pet}/medications", Medication(name));

    private async Task<Uri> CreateAsync(string url, object body)
    {
        var response = await _client.PostAsJsonAsync(url, body, Token);
        response.EnsureSuccessStatusCode();
        return response.Headers.Location!;
    }
}
