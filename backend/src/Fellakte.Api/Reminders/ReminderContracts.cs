using Fellakte.Application.Reminders;
using Fellakte.Domain.Medications;

namespace Fellakte.Api.Reminders;

public sealed record DailyRemindersResponse(
    DateOnly Date,
    IReadOnlyList<MedicationReminderResponse> Medications,
    IReadOnlyList<VaccinationReminderResponse> Vaccinations)
{
    public static DailyRemindersResponse From(DailyReminders reminders) =>
        new(reminders.Date,
            [.. reminders.Medications.Select(MedicationReminderResponse.From)],
            [.. reminders.Vaccinations.Select(VaccinationReminderResponse.From)]);
}

public sealed record MedicationReminderResponse(
    Guid PetId,
    string PetName,
    Guid MedicationId,
    string Name,
    DosageForm Form,
    decimal DoseAmount,
    DoseUnit DoseUnit,
    TimeOnly? Time,
    DateTimeOffset? GivenAt)
{
    public static MedicationReminderResponse From(MedicationReminder reminder) =>
        new(reminder.Pet.Id, reminder.Pet.Name, reminder.Medication.Id, reminder.Medication.Name,
            reminder.Medication.Form, reminder.Medication.DoseAmount, reminder.Medication.DoseUnit,
            reminder.Time, reminder.GivenAt);
}

public sealed record VaccinationReminderResponse(
    Guid PetId,
    string PetName,
    Guid VaccinationId,
    string Vaccine,
    DateOnly? ValidUntil,
    bool IsExpired)
{
    public static VaccinationReminderResponse From(VaccinationReminder reminder) =>
        new(reminder.Pet.Id, reminder.Pet.Name, reminder.Vaccination.Id, reminder.Vaccination.Vaccine,
            reminder.Vaccination.ValidUntil, reminder.IsExpired);
}
