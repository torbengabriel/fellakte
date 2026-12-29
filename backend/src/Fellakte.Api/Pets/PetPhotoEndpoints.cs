using Fellakte.Application.Pets;
using Fellakte.Domain.Pets;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Pets;

public static class PetPhotoEndpoints
{
    public static IEndpointRouteBuilder MapPetPhotoEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes.MapGroup("/api/pets/{petId:guid}/photo").WithTags("Pets");

        group.MapGet("/{id:guid}", GetAsync);
        group.MapPut("/", ChangeAsync);
        group.MapDelete("/", RemoveAsync);

        return routes;
    }

    private static async Task<Results<FileContentHttpResult, NotFound>> GetAsync(
        Guid petId, Guid id, IPetPhotoService photos, HttpResponse response, CancellationToken cancellationToken)
    {
        var photo = await photos.FindAsync(petId, id, cancellationToken);
        if (photo is null)
        {
            return TypedResults.NotFound();
        }

        // A new picture gets a new address, so this one can be kept for good.
        response.Headers.CacheControl = "private, max-age=31536000, immutable";
        response.Headers.XContentTypeOptions = "nosniff";
        return TypedResults.File(photo.Content, photo.ContentType);
    }

    /// <summary>The body of the request is the picture itself.</summary>
    private static async Task<Results<Ok<PetResponse>, NotFound>> ChangeAsync(
        Guid petId, Stream body, IPetPhotoService photos, CancellationToken cancellationToken)
    {
        var content = await ReadAsync(body, cancellationToken);
        var pet = await photos.ChangeAsync(petId, content, cancellationToken);
        return pet is null ? TypedResults.NotFound() : TypedResults.Ok(PetResponse.From(pet));
    }

    private static async Task<Results<NoContent, NotFound>> RemoveAsync(
        Guid petId, IPetPhotoService photos, CancellationToken cancellationToken) =>
        await photos.RemoveAsync(petId, cancellationToken) ? TypedResults.NoContent() : TypedResults.NotFound();

    /// <summary>Stops as soon as the picture is known to be too large. The domain then rejects it.</summary>
    private static async Task<byte[]> ReadAsync(Stream body, CancellationToken cancellationToken)
    {
        using var content = new MemoryStream();
        var buffer = new byte[64 * 1024];
        int count;

        while (content.Length <= PetPhoto.MaxBytes && (count = await body.ReadAsync(buffer, cancellationToken)) > 0)
        {
            content.Write(buffer, 0, count);
        }

        return content.ToArray();
    }
}
