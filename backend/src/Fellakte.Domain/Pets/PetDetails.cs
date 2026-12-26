namespace Fellakte.Domain.Pets;

/// <summary>The editable data of a pet, not yet validated.</summary>
public sealed record PetDetails(
    string? Name,
    Species Species,
    string? Breed,
    DateOnly? DateOfBirth,
    string? ChipNumber);
