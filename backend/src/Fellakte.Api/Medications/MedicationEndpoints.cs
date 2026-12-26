using Fellakte.Application.Medications;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Medications;

public static class MedicationEndpoints
{
    public static IEndpointRouteBuilder MapMedicationEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes.MapGroup("/api/pets/{petId:guid}/medications").WithTags("Medications");

        group.MapGet("/", ListAsync);
        group.MapGet("/{id:guid}", GetAsync);
        group.MapPost("/", CreateAsync);
        group.MapPut("/{id:guid}", UpdateAsync);
        group.MapDelete("/{id:guid}", DeleteAsync);

        return routes;
    }

    private static async Task<Results<Ok<MedicationResponse[]>, NotFound>> ListAsync(
        Guid petId, IMedicationService medications, CancellationToken cancellationToken)
    {
        var all = await medications.ListAsync(petId, cancellationToken);
        return all is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(all.Select(MedicationResponse.From).ToArray());
    }

    private static async Task<Results<Ok<MedicationResponse>, NotFound>> GetAsync(
        Guid petId, Guid id, IMedicationService medications, CancellationToken cancellationToken)
    {
        var medication = await medications.FindAsync(petId, id, cancellationToken);
        return medication is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(MedicationResponse.From(medication));
    }

    private static async Task<Results<Created<MedicationResponse>, NotFound>> CreateAsync(
        Guid petId, MedicationRequest request, IMedicationService medications,
        CancellationToken cancellationToken)
    {
        var medication = await medications.CreateAsync(petId, request.ToDetails(), cancellationToken);
        return medication is null
            ? TypedResults.NotFound()
            : TypedResults.Created(
                $"/api/pets/{petId}/medications/{medication.Id}", MedicationResponse.From(medication));
    }

    private static async Task<Results<Ok<MedicationResponse>, NotFound>> UpdateAsync(
        Guid petId, Guid id, MedicationRequest request, IMedicationService medications,
        CancellationToken cancellationToken)
    {
        var medication = await medications.UpdateAsync(petId, id, request.ToDetails(), cancellationToken);
        return medication is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(MedicationResponse.From(medication));
    }

    private static async Task<Results<NoContent, NotFound>> DeleteAsync(
        Guid petId, Guid id, IMedicationService medications, CancellationToken cancellationToken) =>
        await medications.DeleteAsync(petId, id, cancellationToken)
            ? TypedResults.NoContent()
            : TypedResults.NotFound();
}
