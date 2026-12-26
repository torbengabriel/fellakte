using Fellakte.Application.Common;
using Fellakte.Application.Pets;
using Fellakte.Domain.Medications;
using Fellakte.Domain.Pets;
using Fellakte.Domain.Vaccinations;

namespace Fellakte.Application.Reminders;

public sealed class ReminderService(IPetRepository pets, IReminderReader reader, TimeProvider clock)
    : IReminderService
{
    /// <summary>How long before a vaccination expires the reminder appears.</summary>
    public const int VaccinationNoticeDays = 30;

    public async Task<DailyReminders> GetTodayAsync(CancellationToken cancellationToken)
    {
        var today = clock.GetToday();
        var petsById = (await pets.ListAsync(cancellationToken)).ToDictionary(pet => pet.Id);
        var medications = await reader.ListActiveMedicationsAsync(today, cancellationToken);
        var intakes = await reader.ListIntakesAsync(today, cancellationToken);
        var vaccinations = await reader.ListVaccinationsAsync(cancellationToken);

        return new DailyReminders(
            today,
            RemindOfMedications(petsById, medications, intakes, today),
            RemindOfVaccinations(petsById, vaccinations, today));
    }

    private static List<MedicationReminder> RemindOfMedications(
        Dictionary<Guid, Pet> pets, IEnumerable<Medication> medications,
        IEnumerable<MedicationIntake> intakes, DateOnly today)
    {
        var givenAt = intakes.ToDictionary(intake => (intake.MedicationId, intake.Time), intake => intake.GivenAt);

        return
        [
            .. from medication in medications
               where medication.IsDueOn(today) && pets.ContainsKey(medication.PetId)
               from time in ScheduledTimes(medication)
               orderby time, medication.Name
               select new MedicationReminder(
                   pets[medication.PetId],
                   medication,
                   time,
                   givenAt.TryGetValue((medication.Id, time), out var at) ? at : null),
        ];
    }

    private static IEnumerable<TimeOnly?> ScheduledTimes(Medication medication) =>
        medication.Times.Count == 0 ? [null] : medication.Times.Select(time => (TimeOnly?)time);

    private static List<VaccinationReminder> RemindOfVaccinations(
        Dictionary<Guid, Pet> pets, IEnumerable<Vaccination> vaccinations, DateOnly today) =>
    [
        .. vaccinations
            .Where(vaccination => pets.ContainsKey(vaccination.PetId))
            // A booster replaces older vaccinations with the same vaccine.
            .GroupBy(vaccination => (vaccination.PetId, Vaccine: vaccination.Vaccine.ToUpperInvariant()))
            .Select(group => group.MaxBy(vaccination => vaccination.VaccinatedOn)!)
            .Where(vaccination => vaccination.ValidUntil <= today.AddDays(VaccinationNoticeDays))
            .OrderBy(vaccination => vaccination.ValidUntil)
            .Select(vaccination => new VaccinationReminder(
                pets[vaccination.PetId], vaccination, vaccination.ValidUntil < today)),
    ];
}
