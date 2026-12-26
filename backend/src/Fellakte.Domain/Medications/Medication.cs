using Fellakte.Domain.Common;

namespace Fellakte.Domain.Medications;

/// <summary>One entry in the medication plan of a pet, e.g. "1/4 tablet every 4 days".</summary>
public sealed class Medication
{
    public const int MaxNameLength = 100;
    public const decimal MaxDoseAmount = 10_000;
    public const int MaxDoseDecimals = 3;
    public const int MaxIntervalDays = 365;

    private Medication(Guid id, Guid petId)
    {
        Id = id;
        PetId = petId;
    }

    public Guid Id { get; }
    public Guid PetId { get; }
    public string Name { get; private set; } = string.Empty;
    public DosageForm Form { get; private set; }

    /// <summary>Amount per intake. A decimal, because doses such as 0.25 tablets are common.</summary>
    public decimal DoseAmount { get; private set; }

    public DoseUnit DoseUnit { get; private set; }

    /// <summary>Days from one intake day to the next: 1 is daily, 2 is every other day.</summary>
    public int IntervalDays { get; private set; }

    /// <summary>Times on each intake day, in order. Empty if the time does not matter.</summary>
    public IReadOnlyList<TimeOnly> Times { get; private set; } = [];

    /// <summary>First intake day. The interval is counted from here.</summary>
    public DateOnly StartsOn { get; private set; }

    /// <summary>Last possible intake day, or <c>null</c> for long-term medication.</summary>
    public DateOnly? EndsOn { get; private set; }

    public static Medication Create(Guid petId, MedicationDetails details)
    {
        var medication = new Medication(Guid.CreateVersion7(), petId);
        medication.Update(details);
        return medication;
    }

    /// <exception cref="ValidationException">The details are invalid. The medication stays unchanged.</exception>
    public void Update(MedicationDetails details)
    {
        var normalized = Normalize(details);
        Validate(normalized);

        Name = normalized.Name!;
        Form = normalized.Form;
        DoseAmount = normalized.DoseAmount!.Value;
        DoseUnit = normalized.DoseUnit;
        IntervalDays = normalized.IntervalDays!.Value;
        Times = normalized.Times!;
        StartsOn = normalized.StartsOn!.Value;
        EndsOn = normalized.EndsOn;
    }

    public bool IsDueOn(DateOnly date) =>
        date >= StartsOn
        && (EndsOn is null || date <= EndsOn)
        && (date.DayNumber - StartsOn.DayNumber) % IntervalDays == 0;

    private static MedicationDetails Normalize(MedicationDetails details) => details with
    {
        Name = details.Name.TrimToNull(),
        Times = [.. (details.Times ?? []).Distinct().Order()],
    };

    private static void Validate(MedicationDetails details)
    {
        var errors = new ValidationErrors();

        if (details.Name is null)
        {
            errors.Add("name", "Name is required.");
        }

        errors.AddIfTooLong("name", "Name", details.Name, MaxNameLength);

        if (!Enum.IsDefined(details.Form))
        {
            errors.Add("form", "Form is required.");
        }

        if (details.DoseAmount is not { } amount)
        {
            errors.Add("doseAmount", "Dose amount is required.");
        }
        else if (amount is <= 0 or > MaxDoseAmount)
        {
            errors.Add("doseAmount", $"Dose amount must be greater than 0 and at most {MaxDoseAmount}.");
        }
        else if (decimal.Round(amount, MaxDoseDecimals) != amount)
        {
            // Never round a dose silently.
            errors.Add("doseAmount", $"Dose amount must not have more than {MaxDoseDecimals} decimal places.");
        }

        if (!Enum.IsDefined(details.DoseUnit))
        {
            errors.Add("doseUnit", "Dose unit is required.");
        }

        if (details.IntervalDays is null)
        {
            errors.Add("intervalDays", "Interval is required.");
        }
        else if (details.IntervalDays is < 1 or > MaxIntervalDays)
        {
            errors.Add("intervalDays", $"Interval must be between 1 and {MaxIntervalDays} days.");
        }

        if (details.StartsOn is null)
        {
            errors.Add("startsOn", "Start date is required.");
        }

        if (details.EndsOn < details.StartsOn)
        {
            errors.Add("endsOn", "End date must not be before the start date.");
        }

        errors.ThrowIfAny();
    }
}
