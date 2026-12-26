using Fellakte.Application.Vaccinations;
using Fellakte.Domain.Vaccinations;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Vaccinations;

internal sealed class VaccinationRepository(FellakteDbContext db) : IVaccinationRepository
{
    public async Task<IReadOnlyList<Vaccination>> ListAsync(Guid petId, CancellationToken cancellationToken) =>
        await db.Vaccinations
            .AsNoTracking()
            .Where(vaccination => vaccination.PetId == petId)
            .OrderByDescending(vaccination => vaccination.VaccinatedOn)
            .ThenByDescending(vaccination => vaccination.Id)
            .ToListAsync(cancellationToken);

    public Task<Vaccination?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        db.Vaccinations.SingleOrDefaultAsync(
            vaccination => vaccination.Id == id && vaccination.PetId == petId, cancellationToken);

    public async Task AddAsync(Vaccination vaccination, CancellationToken cancellationToken)
    {
        db.Vaccinations.Add(vaccination);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task UpdateAsync(Vaccination vaccination, CancellationToken cancellationToken)
    {
        db.Vaccinations.Update(vaccination);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        await db.Vaccinations
            .Where(vaccination => vaccination.Id == id && vaccination.PetId == petId)
            .ExecuteDeleteAsync(cancellationToken) > 0;
}
