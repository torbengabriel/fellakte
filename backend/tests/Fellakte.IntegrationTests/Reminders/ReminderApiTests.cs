using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests.Reminders;

/// <remarks>According to <see cref="FixedClock"/>, today is June 16, 2026.</remarks>
public class ReminderApiTests(ApiFactory factory)
{
    private const string Today = "2026-06-16";

    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Today_is_the_day_in_the_local_time_zone()
    {
        var reminders = await _client.GetFromJsonAsync<JsonObject>("/api/reminders", Token);

        Assert.Equal(Today, (string?)reminders!["date"]);
    }

    [Fact]
    public async Task Medications_due_today_are_listed_by_time()
    {
        var pet = await CreatePetAsync();
        await CreateMedicationAsync(pet, "Every 4 days, due", "2026-06-12", 4, "18:00", "08:00");
        await CreateMedicationAsync(pet, "Every 4 days, not due", "2026-06-13", 4, "08:00");
        await CreateMedicationAsync(pet, "Daily, any time", "2026-01-01", 1);
        await CreateMedicationAsync(pet, "Starts tomorrow", "2026-06-17", 1);

        var medications = await GetRemindersAsync("medications", pet);

        Assert.Equal(
            [("Daily, any time", null), ("Every 4 days, due", "08:00"), ("Every 4 days, due", "18:00")],
            medications.Select(item => ((string)item["name"]!, (string?)item["time"])));
        Assert.All(medications, item => Assert.Equal("Peppy", (string?)item["petName"]));
        Assert.All(medications, item => Assert.Null(item["givenAt"]));
    }

    [Fact]
    public async Task Dose_can_be_marked_as_given_and_undone()
    {
        var pet = await CreatePetAsync();
        var medication = await CreateMedicationAsync(pet, "Beispielmittel", Today, 1, "08:00", "18:00");
        var intake = $"{medication}/intakes/{Today}?time=08:00";

        // Twice, e.g. because two people tap at the same time.
        Assert.Equal(HttpStatusCode.NoContent, (await _client.PutAsync(intake, null, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await _client.PutAsync(intake, null, Token)).StatusCode);

        var given = await GetRemindersAsync("medications", pet);
        Assert.NotNull(given[0]["givenAt"]);
        Assert.Null(given[1]["givenAt"]);

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(intake, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(intake, Token)).StatusCode);

        Assert.All(await GetRemindersAsync("medications", pet), item => Assert.Null(item["givenAt"]));
    }

    [Fact]
    public async Task Dose_without_time_can_be_marked_as_given_and_undone()
    {
        var pet = await CreatePetAsync();
        var intake = $"{await CreateMedicationAsync(pet, "Beispielmittel", Today, 1)}/intakes/{Today}";

        Assert.Equal(HttpStatusCode.NoContent, (await _client.PutAsync(intake, null, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await _client.PutAsync(intake, null, Token)).StatusCode);
        Assert.NotNull(Assert.Single(await GetRemindersAsync("medications", pet))["givenAt"]);

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(intake, Token)).StatusCode);
        Assert.Null(Assert.Single(await GetRemindersAsync("medications", pet))["givenAt"]);
    }

    [Fact]
    public async Task Dose_that_is_not_in_the_plan_is_rejected()
    {
        var medication = await CreateMedicationAsync(await CreatePetAsync(), "Beispielmittel", Today, 1, "08:00");

        var response = await _client.PutAsync($"{medication}/intakes/2026-06-17?time=09:00", null, Token);

        var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["date", "time"], errors.Select(error => error.Key));
    }

    [Fact]
    public async Task Unknown_medication_cannot_be_given()
    {
        var url = $"{await CreatePetAsync()}/medications/{Guid.NewGuid()}/intakes/{Today}";

        Assert.Equal(HttpStatusCode.NotFound, (await _client.PutAsync(url, null, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync(url, Token)).StatusCode);
    }

    [Fact]
    public async Task Vaccinations_are_listed_from_30_days_before_they_expire()
    {
        var pet = await CreatePetAsync();
        await CreateVaccinationAsync(pet, "Expires in 31 days", "2026-07-17");
        await CreateVaccinationAsync(pet, "Expires in 30 days", "2026-07-16");
        await CreateVaccinationAsync(pet, "Last day", Today);
        await CreateVaccinationAsync(pet, "Expired", "2026-06-15");
        await CreateVaccinationAsync(pet, "No expiry known", null);

        var vaccinations = await GetRemindersAsync("vaccinations", pet);

        Assert.Equal(
            [("Expired", true), ("Last day", false), ("Expires in 30 days", false)],
            vaccinations.Select(item => ((string)item["vaccine"]!, (bool)item["isExpired"]!)));
    }

    [Fact]
    public async Task Booster_replaces_the_old_vaccination()
    {
        var pet = await CreatePetAsync();
        await CreateVaccinationAsync(pet, "Tollwut", "2026-06-01", vaccinatedOn: "2023-06-01");
        await CreateVaccinationAsync(pet, "tollwut", "2029-06-01", vaccinatedOn: "2026-06-01");

        Assert.Empty(await GetRemindersAsync("vaccinations", pet));
    }

    private Task<Uri> CreatePetAsync() => _client.CreateAsync("/api/pets", new { name = "Peppy", species = "dog" });

    private Task<Uri> CreateMedicationAsync(
        Uri pet, string name, string startsOn, int intervalDays, params string[] times) =>
        _client.CreateAsync(
            $"{pet}/medications",
            new { name, form = "tablet", doseAmount = 0.25, doseUnit = "piece", intervalDays, times, startsOn });

    private Task<Uri> CreateVaccinationAsync(
        Uri pet, string vaccine, string? validUntil, string vaccinatedOn = "2025-06-01") =>
        _client.CreateAsync($"{pet}/vaccinations", new { vaccine, vaccinatedOn, validUntil });

    /// <summary>Other tests share the database, so only the reminders of one pet are returned.</summary>
    private async Task<JsonNode[]> GetRemindersAsync(string kind, Uri pet)
    {
        var petId = pet.ToString().Split('/')[^1];
        var reminders = await _client.GetFromJsonAsync<JsonObject>("/api/reminders", Token);
        return [.. reminders![kind]!.AsArray().Where(item => (string?)item!["petId"] == petId).Select(item => item!)];
    }
}
