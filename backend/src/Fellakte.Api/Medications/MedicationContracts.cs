using Fellakte.Domain.Medications;

namespace Fellakte.Api.Medications;

public sealed record MedicationRequest(
    string? Name,
    DosageForm? Form,
    decimal? DoseAmount,
    DoseUnit? DoseUnit,
    int? IntervalDays,
    DateOnly? StartsOn,
    IReadOnlyList<TimeOnly>? Times = null,
    DateOnly? EndsOn = null)
{
    public MedicationDetails ToDetails() =>
        new(Name, Form.GetValueOrDefault(), DoseAmount, DoseUnit.GetValueOrDefault(), IntervalDays, Times,
            StartsOn, EndsOn);
}

public sealed record MedicationResponse(
    Guid Id,
    Guid PetId,
    string Name,
    DosageForm Form,
    decimal DoseAmount,
    DoseUnit DoseUnit,
    int IntervalDays,
    IReadOnlyList<TimeOnly> Times,
    DateOnly StartsOn,
    DateOnly? EndsOn)
{
    public static MedicationResponse From(Medication medication) =>
        new(medication.Id, medication.PetId, medication.Name, medication.Form, medication.DoseAmount,
            medication.DoseUnit, medication.IntervalDays, medication.Times, medication.StartsOn, medication.EndsOn);
}
