using Fellakte.Application.Medications;
using Fellakte.Domain.Medications;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Medications;

internal sealed class MedicationRepository(FellakteDbContext db) : IMedicationRepository
{
    public async Task<IReadOnlyList<Medication>> ListAsync(Guid petId, CancellationToken cancellationToken) =>
        await db.Medications
            .AsNoTracking()
            .Where(medication => medication.PetId == petId)
            .OrderBy(medication => medication.Name)
            .ThenBy(medication => medication.Id)
            .ToListAsync(cancellationToken);

    public Task<Medication?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        db.Medications.SingleOrDefaultAsync(
            medication => medication.Id == id && medication.PetId == petId, cancellationToken);

    public async Task AddAsync(Medication medication, CancellationToken cancellationToken)
    {
        db.Medications.Add(medication);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task UpdateAsync(Medication medication, CancellationToken cancellationToken)
    {
        db.Medications.Update(medication);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        await db.Medications
            .Where(medication => medication.Id == id && medication.PetId == petId)
            .ExecuteDeleteAsync(cancellationToken) > 0;
}
