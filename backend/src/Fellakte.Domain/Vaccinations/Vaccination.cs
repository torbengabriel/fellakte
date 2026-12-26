using Fellakte.Domain.Common;

namespace Fellakte.Domain.Vaccinations;

/// <summary>One entry in the vaccination record of a pet.</summary>
public sealed class Vaccination
{
    public const int MaxVaccineLength = 100;
    public const int MaxVeterinarianLength = 100;
    public const int MaxBatchNumberLength = 50;

    private Vaccination(Guid id, Guid petId)
    {
        Id = id;
        PetId = petId;
    }

    public Guid Id { get; }
    public Guid PetId { get; }
    public string Vaccine { get; private set; } = string.Empty;
    public DateOnly VaccinatedOn { get; private set; }

    /// <summary>Last day of protection, if known.</summary>
    public DateOnly? ValidUntil { get; private set; }

    public string? Veterinarian { get; private set; }
    public string? BatchNumber { get; private set; }

    public static Vaccination Create(Guid petId, VaccinationDetails details, DateOnly today)
    {
        var vaccination = new Vaccination(Guid.CreateVersion7(), petId);
        vaccination.Update(details, today);
        return vaccination;
    }

    /// <exception cref="ValidationException">The details are invalid. The vaccination stays unchanged.</exception>
    public void Update(VaccinationDetails details, DateOnly today)
    {
        var normalized = Normalize(details);
        Validate(normalized, today);

        Vaccine = normalized.Vaccine!;
        VaccinatedOn = normalized.VaccinatedOn!.Value;
        ValidUntil = normalized.ValidUntil;
        Veterinarian = normalized.Veterinarian;
        BatchNumber = normalized.BatchNumber;
    }

    private static VaccinationDetails Normalize(VaccinationDetails details) => details with
    {
        Vaccine = details.Vaccine.TrimToNull(),
        Veterinarian = details.Veterinarian.TrimToNull(),
        BatchNumber = details.BatchNumber.TrimToNull(),
    };

    private static void Validate(VaccinationDetails details, DateOnly today)
    {
        var errors = new ValidationErrors();

        if (details.Vaccine is null)
        {
            errors.Add("vaccine", "Vaccine is required.");
        }

        errors.AddIfTooLong("vaccine", "Vaccine", details.Vaccine, MaxVaccineLength);

        if (details.VaccinatedOn is null)
        {
            errors.Add("vaccinatedOn", "Vaccination date is required.");
        }
        else if (details.VaccinatedOn > today)
        {
            errors.Add("vaccinatedOn", "Vaccination date must not be in the future.");
        }

        if (details.ValidUntil <= details.VaccinatedOn)
        {
            errors.Add("validUntil", "Valid until must be after the vaccination date.");
        }

        errors.AddIfTooLong("veterinarian", "Veterinarian", details.Veterinarian, MaxVeterinarianLength);
        errors.AddIfTooLong("batchNumber", "Batch number", details.BatchNumber, MaxBatchNumberLength);

        errors.ThrowIfAny();
    }
}
