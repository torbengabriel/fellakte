using Fellakte.Domain.Common;

namespace Fellakte.Domain.Pets;

public sealed class Pet
{
    public const int MaxNameLength = 100;
    public const int MaxBreedLength = 100;

    /// <summary>Length of a microchip number according to ISO 11784.</summary>
    public const int ChipNumberLength = 15;

    private Pet(Guid id)
    {
        Id = id;
    }

    public Guid Id { get; }
    public string Name { get; private set; } = string.Empty;
    public Species Species { get; private set; }
    public string? Breed { get; private set; }

    /// <summary>Unknown for many rescue animals, hence optional.</summary>
    public DateOnly? DateOfBirth { get; private set; }

    public string? ChipNumber { get; private set; }

    public static Pet Create(PetDetails details, DateOnly today)
    {
        var pet = new Pet(Guid.CreateVersion7());
        pet.Update(details, today);
        return pet;
    }

    /// <exception cref="ValidationException">The details are invalid. The pet stays unchanged.</exception>
    public void Update(PetDetails details, DateOnly today)
    {
        var normalized = Normalize(details);
        Validate(normalized, today);

        Name = normalized.Name!;
        Species = normalized.Species;
        Breed = normalized.Breed;
        DateOfBirth = normalized.DateOfBirth;
        ChipNumber = normalized.ChipNumber;
    }

    private static PetDetails Normalize(PetDetails details) => details with
    {
        Name = TrimToNull(details.Name),
        Breed = TrimToNull(details.Breed),
        // Chip numbers are often printed in groups, e.g. "276 0981 0123 4567".
        ChipNumber = TrimToNull(details.ChipNumber?.Replace(" ", string.Empty)),
    };

    private static void Validate(PetDetails details, DateOnly today)
    {
        var errors = new Dictionary<string, string[]>();

        if (details.Name is null)
        {
            errors["name"] = ["Name is required."];
        }
        else if (details.Name.Length > MaxNameLength)
        {
            errors["name"] = [$"Name must not exceed {MaxNameLength} characters."];
        }

        if (!Enum.IsDefined(details.Species))
        {
            errors["species"] = ["Species is required."];
        }

        if (details.Breed?.Length > MaxBreedLength)
        {
            errors["breed"] = [$"Breed must not exceed {MaxBreedLength} characters."];
        }

        if (details.DateOfBirth > today)
        {
            errors["dateOfBirth"] = ["Date of birth must not be in the future."];
        }

        if (details.ChipNumber is { } chip && (chip.Length != ChipNumberLength || !chip.All(char.IsAsciiDigit)))
        {
            errors["chipNumber"] = [$"Chip number must have exactly {ChipNumberLength} digits."];
        }

        if (errors.Count > 0)
        {
            throw new ValidationException(errors);
        }
    }

    private static string? TrimToNull(string? value) =>
        string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}
