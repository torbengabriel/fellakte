using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;

namespace Fellakte.IntegrationTests.Appointments;

public class AppointmentApiTests(ApiFactory factory)
{
    private static readonly byte[] Photo = [0xFF, 0xD8, 0xFF, 1];

    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Created_appointment_can_be_read_back()
    {
        var url = await _client.CreateAsync($"{await CreatePetAsync()}/appointments", new
        {
            reason = "Kontrolle",
            date = "2026-06-20",
            time = "10:30",
            veterinarian = "Dr. Sommer",
            notes = "Nüchtern kommen",
        });

        var appointment = await ReadAsync(url);
        Assert.Equal("Kontrolle", (string?)appointment["reason"]);
        Assert.Equal("2026-06-20", (string?)appointment["date"]);
        Assert.Equal("10:30", (string?)appointment["time"]);
        Assert.Equal("Dr. Sommer", (string?)appointment["veterinarian"]);
        Assert.Equal("Nüchtern kommen", (string?)appointment["notes"]);
        Assert.Empty(appointment["photoIds"]!.AsArray());
    }

    [Fact]
    public async Task Lists_are_in_the_order_of_time()
    {
        var pet = await CreatePetAsync();
        var otherPet = await CreatePetAsync();
        var third = await CreateAppointmentAsync(pet, "2026-06-20", "15:00");
        var second = await CreateAppointmentAsync(otherPet, "2026-06-20", "08:00");
        var first = await CreateAppointmentAsync(pet, "2026-06-01", null);

        Assert.Equal([Id(first), Id(third)], (await ListAsync($"{pet}/appointments")).Select(Id));

        // Other tests share the database.
        var all = (await ListAsync("/api/appointments")).Select(Id).ToList();
        Assert.Equal([Id(first), Id(second), Id(third)], all.Where(id => id == Id(first) || id == Id(second) || id == Id(third)));
    }

    [Fact]
    public async Task Update_is_stored_and_keeps_the_photos()
    {
        var url = await CreateAppointmentAsync(await CreatePetAsync(), "2026-06-20", "10:30");
        await AddPhotoAsync(url);

        var response = await _client.PutAsJsonAsync(
            url, new { reason = "Impfung", date = "2026-06-21", notes = "Impfpass mitnehmen" }, Token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var appointment = await ReadAsync(url);
        Assert.Equal("Impfung", (string?)appointment["reason"]);
        Assert.Equal("2026-06-21", (string?)appointment["date"]);
        Assert.Null(appointment["time"]);
        Assert.Single(appointment["photoIds"]!.AsArray());
    }

    [Fact]
    public async Task Photos_can_be_added_loaded_and_deleted()
    {
        var pet = await CreatePetAsync();
        var url = await CreateAppointmentAsync(pet, "2026-06-20", null);
        var first = await AddPhotoAsync(url);
        var second = await AddPhotoAsync(url);

        Assert.Equal(Photo, await _client.GetByteArrayAsync(first, Token));
        Assert.Equal(2, (await ReadAsync(url))["photoIds"]!.AsArray().Count);
        Assert.Equal(2, Assert.Single(await ListAsync($"{pet}/appointments"))["photoIds"]!.AsArray().Count);

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(first, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(first, Token)).StatusCode);
        Assert.Equal(Id(second), (string?)Assert.Single((await ReadAsync(url))["photoIds"]!.AsArray()));
    }

    [Fact]
    public async Task Not_more_than_ten_photos_are_accepted()
    {
        var url = await CreateAppointmentAsync(await CreatePetAsync(), "2026-06-20", null);
        for (var i = 0; i < 10; i++)
        {
            await AddPhotoAsync(url);
        }

        var response = await _client.PostAsync($"{url}/photos", new ByteArrayContent(Photo), Token);

        var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["photo"], errors.Select(error => error.Key));
    }

    [Fact]
    public async Task Deleting_the_pet_deletes_appointments_and_photos()
    {
        var pet = await CreatePetAsync();
        var url = await CreateAppointmentAsync(pet, "2026-06-20", null);
        var photo = await AddPhotoAsync(url);

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(pet, Token)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(url, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(photo, Token)).StatusCode);
    }

    [Fact]
    public async Task Nothing_is_reachable_through_another_pet()
    {
        var url = await CreateAppointmentAsync(await CreatePetAsync(), "2026-06-20", null);
        var photo = await AddPhotoAsync(url);
        var wrongUrl = $"{await CreatePetAsync()}/appointments/{Id(url)}";

        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(wrongUrl, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync(wrongUrl, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.PostAsync($"{wrongUrl}/photos", new ByteArrayContent(Photo), Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.GetAsync($"{wrongUrl}/photos/{Id(photo)}", Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.DeleteAsync($"{wrongUrl}/photos/{Id(photo)}", Token)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await _client.GetAsync(photo, Token)).StatusCode);
    }

    [Fact]
    public async Task Invalid_or_unknown_is_rejected()
    {
        var response = await _client.PostAsJsonAsync($"{await CreatePetAsync()}/appointments", new { }, Token);
        var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
        Assert.Equal(["reason", "date"], errors.Select(error => error.Key));

        var unknown = $"/api/pets/{Guid.NewGuid()}/appointments";
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync(unknown, Token)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await _client.PostAsJsonAsync(unknown, new { reason = "x", date = "2026-06-20" }, Token)).StatusCode);
    }

    private Task<Uri> CreatePetAsync() => _client.CreateAsync("/api/pets", new { name = "Peppy", species = "dog" });

    private Task<Uri> CreateAppointmentAsync(Uri pet, string date, string? time) =>
        _client.CreateAsync($"{pet}/appointments", new { reason = "Kontrolle", date, time });

    private async Task<Uri> AddPhotoAsync(Uri appointment)
    {
        var response = await _client.PostAsync($"{appointment}/photos", new ByteArrayContent(Photo), Token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return response.Headers.Location!;
    }

    private async Task<JsonObject> ReadAsync(Uri url) => await (await _client.GetAsync(url, Token)).ReadJsonAsync();

    private async Task<JsonNode[]> ListAsync(string url) =>
        [.. (await _client.GetFromJsonAsync<JsonArray>(url, Token))!.Select(item => item!)];

    private static string Id(Uri url) => url.ToString().Split('/')[^1];

    private static string Id(JsonNode item) => (string)item["id"]!;
}
