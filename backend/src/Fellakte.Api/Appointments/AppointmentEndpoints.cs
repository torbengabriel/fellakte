using Fellakte.Application.Appointments;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Appointments;

public static class AppointmentEndpoints
{
    public static IEndpointRouteBuilder MapAppointmentEndpoints(this IEndpointRouteBuilder routes)
    {
        routes.MapGet("/api/appointments", ListAllAsync).WithTags("Appointments");

        var group = routes.MapGroup("/api/pets/{petId:guid}/appointments").WithTags("Appointments");

        group.MapGet("/", ListAsync);
        group.MapGet("/{id:guid}", GetAsync);
        group.MapPost("/", CreateAsync);
        group.MapPut("/{id:guid}", UpdateAsync);
        group.MapDelete("/{id:guid}", DeleteAsync);

        return routes;
    }

    private static async Task<Ok<AppointmentResponse[]>> ListAllAsync(
        IAppointmentService appointments, CancellationToken cancellationToken)
    {
        var all = await appointments.ListAllAsync(cancellationToken);
        return TypedResults.Ok(all.Select(AppointmentResponse.From).ToArray());
    }

    private static async Task<Results<Ok<AppointmentResponse[]>, NotFound>> ListAsync(
        Guid petId, IAppointmentService appointments, CancellationToken cancellationToken)
    {
        var all = await appointments.ListAsync(petId, cancellationToken);
        return all is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(all.Select(AppointmentResponse.From).ToArray());
    }

    private static async Task<Results<Ok<AppointmentResponse>, NotFound>> GetAsync(
        Guid petId, Guid id, IAppointmentService appointments, CancellationToken cancellationToken)
    {
        var item = await appointments.FindAsync(petId, id, cancellationToken);
        return item is null ? TypedResults.NotFound() : TypedResults.Ok(AppointmentResponse.From(item));
    }

    private static async Task<Results<Created<AppointmentResponse>, NotFound>> CreateAsync(
        Guid petId, AppointmentRequest request, IAppointmentService appointments,
        CancellationToken cancellationToken)
    {
        var item = await appointments.CreateAsync(petId, request.ToDetails(), cancellationToken);
        return item is null
            ? TypedResults.NotFound()
            : TypedResults.Created(
                $"/api/pets/{petId}/appointments/{item.Appointment.Id}", AppointmentResponse.From(item));
    }

    private static async Task<Results<Ok<AppointmentResponse>, NotFound>> UpdateAsync(
        Guid petId, Guid id, AppointmentRequest request, IAppointmentService appointments,
        CancellationToken cancellationToken)
    {
        var item = await appointments.UpdateAsync(petId, id, request.ToDetails(), cancellationToken);
        return item is null ? TypedResults.NotFound() : TypedResults.Ok(AppointmentResponse.From(item));
    }

    private static async Task<Results<NoContent, NotFound>> DeleteAsync(
        Guid petId, Guid id, IAppointmentService appointments, CancellationToken cancellationToken) =>
        await appointments.DeleteAsync(petId, id, cancellationToken)
            ? TypedResults.NoContent()
            : TypedResults.NotFound();
}
