using Fellakte.Domain.Medications;
using Fellakte.Domain.Pets;
using Fellakte.Domain.Vaccinations;

namespace Fellakte.Application.Reminders;

public sealed record DailyReminders(
    DateOnly Date,
    IReadOnlyList<MedicationReminder> Medications,
    IReadOnlyList<VaccinationReminder> Vaccinations);

/// <param name="Time">Scheduled time, or <c>null</c> if the time does not matter.</param>
/// <param name="GivenAt">When the dose was given, or <c>null</c> if it is still open.</param>
public sealed record MedicationReminder(Pet Pet, Medication Medication, TimeOnly? Time, DateTimeOffset? GivenAt);

public sealed record VaccinationReminder(Pet Pet, Vaccination Vaccination, bool IsExpired);
