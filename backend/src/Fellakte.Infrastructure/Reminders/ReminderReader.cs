using Fellakte.Application.Reminders;
using Fellakte.Domain.Medications;
using Fellakte.Domain.Vaccinations;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Reminders;

internal sealed class ReminderReader(FellakteDbContext db) : IReminderReader
{
    public async Task<IReadOnlyList<Medication>> ListActiveMedicationsAsync(
        DateOnly date, CancellationToken cancellationToken) =>
        await db.Medications
            .AsNoTracking()
            .Where(medication => medication.StartsOn <= date
                && (medication.EndsOn == null || medication.EndsOn >= date))
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<MedicationIntake>> ListIntakesAsync(
        DateOnly date, CancellationToken cancellationToken) =>
        await db.MedicationIntakes
            .AsNoTracking()
            .Where(intake => intake.Date == date)
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<Vaccination>> ListVaccinationsAsync(CancellationToken cancellationToken) =>
        await db.Vaccinations.AsNoTracking().ToListAsync(cancellationToken);
}
