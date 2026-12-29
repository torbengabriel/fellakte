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

    /// <summary>The current photo, or <c>null</c> if there is none.</summary>
    public Guid? PhotoId { get; private set; }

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

    public PetPhoto ChangePhoto(byte[] content)
    {
        var photo = PetPhoto.Create(Id, content);
        PhotoId = photo.Id;
        return photo;
    }

    public void RemovePhoto() => PhotoId = null;

    private static PetDetails Normalize(PetDetails details) => details with
    {
        Name = details.Name.TrimToNull(),
        Breed = details.Breed.TrimToNull(),
        // Chip numbers are often printed in groups, e.g. "276 0981 0123 4567".
        ChipNumber = details.ChipNumber?.Replace(" ", string.Empty).TrimToNull(),
    };

    private static void Validate(PetDetails details, DateOnly today)
    {
        var errors = new ValidationErrors();

        if (details.Name is null)
        {
            errors.Add("name", "Name is required.");
        }

        errors.AddIfTooLong("name", "Name", details.Name, MaxNameLength);

        if (!Enum.IsDefined(details.Species))
        {
            errors.Add("species", "Species is required.");
        }

        errors.AddIfTooLong("breed", "Breed", details.Breed, MaxBreedLength);

        if (details.DateOfBirth > today)
        {
            errors.Add("dateOfBirth", "Date of birth must not be in the future.");
        }

        if (details.ChipNumber is { } chip && (chip.Length != ChipNumberLength || !chip.All(char.IsAsciiDigit)))
        {
            errors.Add("chipNumber", $"Chip number must have exactly {ChipNumberLength} digits.");
        }

        errors.ThrowIfAny();
    }
}
