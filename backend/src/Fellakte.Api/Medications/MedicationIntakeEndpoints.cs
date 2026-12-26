using Fellakte.Application.Medications;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Medications;

/// <summary>Marks doses as given. Both calls can safely be repeated.</summary>
public static class MedicationIntakeEndpoints
{
    public static IEndpointRouteBuilder MapMedicationIntakeEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes
            .MapGroup("/api/pets/{petId:guid}/medications/{medicationId:guid}/intakes/{date}")
            .WithTags("Medications");

        group.MapPut("/", MarkAsGivenAsync);
        group.MapDelete("/", UndoAsync);

        return routes;
    }

    private static async Task<Results<NoContent, NotFound>> MarkAsGivenAsync(
        Guid petId, Guid medicationId, DateOnly date, TimeOnly? time, IMedicationIntakeService intakes,
        CancellationToken cancellationToken) =>
        await intakes.MarkAsGivenAsync(petId, medicationId, date, time, cancellationToken)
            ? TypedResults.NoContent()
            : TypedResults.NotFound();

    private static async Task<Results<NoContent, NotFound>> UndoAsync(
        Guid petId, Guid medicationId, DateOnly date, TimeOnly? time, IMedicationIntakeService intakes,
        CancellationToken cancellationToken) =>
        await intakes.UndoAsync(petId, medicationId, date, time, cancellationToken)
            ? TypedResults.NoContent()
            : TypedResults.NotFound();
}
