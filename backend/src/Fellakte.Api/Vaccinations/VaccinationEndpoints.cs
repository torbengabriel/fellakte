using Fellakte.Application.Vaccinations;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Vaccinations;

public static class VaccinationEndpoints
{
    public static IEndpointRouteBuilder MapVaccinationEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes.MapGroup("/api/pets/{petId:guid}/vaccinations").WithTags("Vaccinations");

        group.MapGet("/", ListAsync);
        group.MapGet("/{id:guid}", GetAsync);
        group.MapPost("/", CreateAsync);
        group.MapPut("/{id:guid}", UpdateAsync);
        group.MapDelete("/{id:guid}", DeleteAsync);

        return routes;
    }

    private static async Task<Results<Ok<VaccinationResponse[]>, NotFound>> ListAsync(
        Guid petId, IVaccinationService vaccinations, CancellationToken cancellationToken)
    {
        var all = await vaccinations.ListAsync(petId, cancellationToken);
        return all is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(all.Select(VaccinationResponse.From).ToArray());
    }

    private static async Task<Results<Ok<VaccinationResponse>, NotFound>> GetAsync(
        Guid petId, Guid id, IVaccinationService vaccinations, CancellationToken cancellationToken)
    {
        var vaccination = await vaccinations.FindAsync(petId, id, cancellationToken);
        return vaccination is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(VaccinationResponse.From(vaccination));
    }

    private static async Task<Results<Created<VaccinationResponse>, NotFound>> CreateAsync(
        Guid petId, VaccinationRequest request, IVaccinationService vaccinations,
        CancellationToken cancellationToken)
    {
        var vaccination = await vaccinations.CreateAsync(petId, request.ToDetails(), cancellationToken);
        return vaccination is null
            ? TypedResults.NotFound()
            : TypedResults.Created(
                $"/api/pets/{petId}/vaccinations/{vaccination.Id}", VaccinationResponse.From(vaccination));
    }

    private static async Task<Results<Ok<VaccinationResponse>, NotFound>> UpdateAsync(
        Guid petId, Guid id, VaccinationRequest request, IVaccinationService vaccinations,
        CancellationToken cancellationToken)
    {
        var vaccination = await vaccinations.UpdateAsync(petId, id, request.ToDetails(), cancellationToken);
        return vaccination is null
            ? TypedResults.NotFound()
            : TypedResults.Ok(VaccinationResponse.From(vaccination));
    }

    private static async Task<Results<NoContent, NotFound>> DeleteAsync(
        Guid petId, Guid id, IVaccinationService vaccinations, CancellationToken cancellationToken) =>
        await vaccinations.DeleteAsync(petId, id, cancellationToken)
            ? TypedResults.NoContent()
            : TypedResults.NotFound();
}
