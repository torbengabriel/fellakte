using Fellakte.Domain.Pets;

namespace Fellakte.Api.Pets;

public sealed record PetRequest(
    string? Name,
    Species? Species,
    string? Breed = null,
    DateOnly? DateOfBirth = null,
    string? ChipNumber = null)
{
    public PetDetails ToDetails() =>
        new(Name, Species.GetValueOrDefault(), Breed, DateOfBirth, ChipNumber);
}

public sealed record PetResponse(
    Guid Id,
    string Name,
    Species Species,
    string? Breed,
    DateOnly? DateOfBirth,
    string? ChipNumber,
    Guid? PhotoId)
{
    public static PetResponse From(Pet pet) =>
        new(pet.Id, pet.Name, pet.Species, pet.Breed, pet.DateOfBirth, pet.ChipNumber, pet.PhotoId);
}
