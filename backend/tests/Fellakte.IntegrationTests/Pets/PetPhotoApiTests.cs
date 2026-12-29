using System.Net;
using System.Net.Http.Json;

namespace Fellakte.IntegrationTests.Pets;

public class PetPhotoApiTests(ApiFactory factory)
{
    private static readonly byte[] FirstPhoto = [0xFF, 0xD8, 0xFF, 1];
    private static readonly byte[] SecondPhoto = [0xFF, 0xD8, 0xFF, 2];

    private readonly HttpClient _client = factory.CreateClient();

    private static CancellationToken Token => TestContext.Current.CancellationToken;

    [Fact]
    public async Task Photo_can_be_stored_and_loaded()
    {
        var pet = await CreatePetAsync();
        Assert.Null(await GetPhotoIdAsync(pet));

        Assert.Equal(HttpStatusCode.OK, (await PutPhotoAsync(pet, FirstPhoto)).StatusCode);

        var response = await _client.GetAsync($"{pet}/photo/{await GetPhotoIdAsync(pet)}", Token);
        Assert.Equal(FirstPhoto, await response.Content.ReadAsByteArrayAsync(Token));
        Assert.Equal("image/jpeg", response.Content.Headers.ContentType?.MediaType);
        Assert.Contains("immutable", response.Headers.CacheControl?.ToString());
    }

    [Fact]
    public async Task New_photo_replaces_the_old_one()
    {
        var pet = await CreatePetAsync();
        await PutPhotoAsync(pet, FirstPhoto);
        var firstId = await GetPhotoIdAsync(pet);

        await PutPhotoAsync(pet, SecondPhoto);

        var secondId = await GetPhotoIdAsync(pet);
        Assert.Equal(SecondPhoto, await _client.GetByteArrayAsync($"{pet}/photo/{secondId}", Token));
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync($"{pet}/photo/{firstId}", Token)).StatusCode);
    }

    [Fact]
    public async Task Editing_the_pet_keeps_the_photo()
    {
        var pet = await CreatePetAsync();
        await PutPhotoAsync(pet, FirstPhoto);
        var id = await GetPhotoIdAsync(pet);

        await _client.PutAsJsonAsync(pet, new { name = "Peppy II", species = "dog" }, Token);

        Assert.Equal(id, await GetPhotoIdAsync(pet));
    }

    [Fact]
    public async Task Photo_can_be_removed()
    {
        var pet = await CreatePetAsync();
        await PutPhotoAsync(pet, FirstPhoto);
        var id = await GetPhotoIdAsync(pet);

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync($"{pet}/photo", Token)).StatusCode);

        Assert.Null(await GetPhotoIdAsync(pet));
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync($"{pet}/photo/{id}", Token)).StatusCode);
    }

    [Fact]
    public async Task Pet_can_be_deleted_together_with_its_photo()
    {
        var pet = await CreatePetAsync();
        await PutPhotoAsync(pet, FirstPhoto);

        Assert.Equal(HttpStatusCode.NoContent, (await _client.DeleteAsync(pet, Token)).StatusCode);
    }

    [Fact]
    public async Task Unusable_photo_is_rejected()
    {
        var pet = await CreatePetAsync();
        byte[] tooLarge = [.. FirstPhoto, .. new byte[6 * 1024 * 1024]];

        foreach (var content in new[] { "text"u8.ToArray(), tooLarge })
        {
            var response = await PutPhotoAsync(pet, content);
            var errors = (await response.ReadJsonAsync(HttpStatusCode.BadRequest))["errors"]!.AsObject();
            Assert.Equal(["photo"], errors.Select(error => error.Key));
        }
    }

    [Fact]
    public async Task Unknown_pet_is_not_found()
    {
        var pet = new Uri($"/api/pets/{Guid.NewGuid()}", UriKind.Relative);

        Assert.Equal(HttpStatusCode.NotFound, (await PutPhotoAsync(pet, FirstPhoto)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.DeleteAsync($"{pet}/photo", Token)).StatusCode);
    }

    private Task<Uri> CreatePetAsync() => _client.CreateAsync("/api/pets", new { name = "Peppy", species = "dog" });

    private Task<HttpResponseMessage> PutPhotoAsync(Uri pet, byte[] content) =>
        _client.PutAsync($"{pet}/photo", new ByteArrayContent(content), Token);

    private async Task<string?> GetPhotoIdAsync(Uri pet) =>
        (string?)(await (await _client.GetAsync(pet, Token)).ReadJsonAsync())["photoId"];
}
