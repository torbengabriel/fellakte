namespace Fellakte.Domain.Medications;

/// <summary>The editable data of a medication, not yet validated.</summary>
public sealed record MedicationDetails(
    string? Name,
    DosageForm Form,
    decimal? DoseAmount,
    DoseUnit DoseUnit,
    int? IntervalDays,
    IReadOnlyList<TimeOnly>? Times,
    DateOnly? StartsOn,
    DateOnly? EndsOn);
