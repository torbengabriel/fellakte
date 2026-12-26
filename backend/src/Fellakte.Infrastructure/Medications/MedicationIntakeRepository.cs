using Fellakte.Application.Medications;
using Fellakte.Domain.Medications;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace Fellakte.Infrastructure.Medications;

internal sealed class MedicationIntakeRepository(FellakteDbContext db) : IMedicationIntakeRepository
{
    public async Task AddAsync(MedicationIntake intake, CancellationToken cancellationToken)
    {
        db.MedicationIntakes.Add(intake);

        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception)
            when (exception.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            // Somebody else was faster. The dose is recorded, which is all that matters.
            db.Entry(intake).State = EntityState.Detached;
        }
    }

    public Task DeleteAsync(
        Guid medicationId, DateOnly date, TimeOnly? time, CancellationToken cancellationToken) =>
        db.MedicationIntakes
            .Where(intake => intake.MedicationId == medicationId && intake.Date == date && intake.Time == time)
            .ExecuteDeleteAsync(cancellationToken);
}
