using Fellakte.Api.Pictures;
using Fellakte.Application.Appointments;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Appointments;

public static class AppointmentPhotoEndpoints
{
    public static IEndpointRouteBuilder MapAppointmentPhotoEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes
            .MapGroup("/api/pets/{petId:guid}/appointments/{appointmentId:guid}/photos")
            .WithTags("Appointments");

        group.MapGet("/{id:guid}", GetAsync);
        group.MapPost("/", AddAsync);
        group.MapDelete("/{id:guid}", DeleteAsync);

        return routes;
    }

    private static async Task<Results<FileContentHttpResult, NotFound>> GetAsync(
        Guid petId, Guid appointmentId, Guid id, IAppointmentPhotoService photos, HttpResponse response,
        CancellationToken cancellationToken)
    {
        var photo = await photos.FindAsync(petId, appointmentId, id, cancellationToken);
        return photo is null ? TypedResults.NotFound() : response.SendPicture(photo.Content, photo.ContentType);
    }

    /// <summary>The body of the request is the picture itself.</summary>
    private static async Task<Results<Created<AppointmentPhotoResponse>, NotFound>> AddAsync(
        Guid petId, Guid appointmentId, Stream body, IAppointmentPhotoService photos,
        CancellationToken cancellationToken)
    {
        var content = await body.ReadPictureAsync(cancellationToken);
        var photo = await photos.AddAsync(petId, appointmentId, content, cancellationToken);
        return photo is null
            ? TypedResults.NotFound()
            : TypedResults.Created(
                $"/api/pets/{petId}/appointments/{appointmentId}/photos/{photo.Id}",
                new AppointmentPhotoResponse(photo.Id));
    }

    private static async Task<Results<NoContent, NotFound>> DeleteAsync(
        Guid petId, Guid appointmentId, Guid id, IAppointmentPhotoService photos,
        CancellationToken cancellationToken) =>
        await photos.DeleteAsync(petId, appointmentId, id, cancellationToken)
            ? TypedResults.NoContent()
            : TypedResults.NotFound();
}
