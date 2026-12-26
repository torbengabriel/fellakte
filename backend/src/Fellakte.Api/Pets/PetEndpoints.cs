using Fellakte.Application.Pets;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Pets;

public static class PetEndpoints
{
    public static IEndpointRouteBuilder MapPetEndpoints(this IEndpointRouteBuilder routes)
    {
        var group = routes.MapGroup("/api/pets").WithTags("Pets");

        group.MapGet("/", ListAsync);
        group.MapGet("/{id:guid}", GetAsync);
        group.MapPost("/", CreateAsync);
        group.MapPut("/{id:guid}", UpdateAsync);
        group.MapDelete("/{id:guid}", DeleteAsync);

        return routes;
    }

    private static async Task<Ok<PetResponse[]>> ListAsync(
        IPetService pets, CancellationToken cancellationToken)
    {
        var all = await pets.ListAsync(cancellationToken);
        return TypedResults.Ok(all.Select(PetResponse.From).ToArray());
    }

    private static async Task<Results<Ok<PetResponse>, NotFound>> GetAsync(
        Guid id, IPetService pets, CancellationToken cancellationToken)
    {
        var pet = await pets.FindAsync(id, cancellationToken);
        return pet is null ? TypedResults.NotFound() : TypedResults.Ok(PetResponse.From(pet));
    }

    private static async Task<Created<PetResponse>> CreateAsync(
        PetRequest request, IPetService pets, CancellationToken cancellationToken)
    {
        var pet = await pets.CreateAsync(request.ToDetails(), cancellationToken);
        return TypedResults.Created($"/api/pets/{pet.Id}", PetResponse.From(pet));
    }

    private static async Task<Results<Ok<PetResponse>, NotFound>> UpdateAsync(
        Guid id, PetRequest request, IPetService pets, CancellationToken cancellationToken)
    {
        var pet = await pets.UpdateAsync(id, request.ToDetails(), cancellationToken);
        return pet is null ? TypedResults.NotFound() : TypedResults.Ok(PetResponse.From(pet));
    }

    private static async Task<Results<NoContent, NotFound>> DeleteAsync(
        Guid id, IPetService pets, CancellationToken cancellationToken) =>
        await pets.DeleteAsync(id, cancellationToken) ? TypedResults.NoContent() : TypedResults.NotFound();
}
