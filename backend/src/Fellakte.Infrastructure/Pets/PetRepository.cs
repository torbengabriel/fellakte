using Fellakte.Application.Pets;
using Fellakte.Domain.Pets;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Pets;

internal sealed class PetRepository(FellakteDbContext db) : IPetRepository
{
    public async Task<IReadOnlyList<Pet>> ListAsync(CancellationToken cancellationToken) =>
        await db.Pets
            .AsNoTracking()
            .OrderBy(pet => pet.Name)
            .ThenBy(pet => pet.Id)
            .ToListAsync(cancellationToken);

    public Task<Pet?> FindAsync(Guid id, CancellationToken cancellationToken) =>
        db.Pets.SingleOrDefaultAsync(pet => pet.Id == id, cancellationToken);

    public async Task AddAsync(Pet pet, CancellationToken cancellationToken)
    {
        db.Pets.Add(pet);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task UpdateAsync(Pet pet, CancellationToken cancellationToken)
    {
        db.Pets.Update(pet);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken) =>
        await db.Pets.Where(pet => pet.Id == id).ExecuteDeleteAsync(cancellationToken) > 0;
}
