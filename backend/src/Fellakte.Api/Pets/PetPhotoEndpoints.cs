using Fellakte.Api.Pictures;
using Fellakte.Application.Pets;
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
        return photo is null ? TypedResults.NotFound() : response.SendPicture(photo.Content, photo.ContentType);
    }

    /// <summary>The body of the request is the picture itself.</summary>
    private static async Task<Results<Ok<PetResponse>, NotFound>> ChangeAsync(
        Guid petId, Stream body, IPetPhotoService photos, CancellationToken cancellationToken)
    {
        var content = await body.ReadPictureAsync(cancellationToken);
        var pet = await photos.ChangeAsync(petId, content, cancellationToken);
        return pet is null ? TypedResults.NotFound() : TypedResults.Ok(PetResponse.From(pet));
    }

    private static async Task<Results<NoContent, NotFound>> RemoveAsync(
        Guid petId, IPetPhotoService photos, CancellationToken cancellationToken) =>
        await photos.RemoveAsync(petId, cancellationToken) ? TypedResults.NoContent() : TypedResults.NotFound();
}
