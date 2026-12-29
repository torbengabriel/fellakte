using Fellakte.Application.Pets;
using Fellakte.Domain.Pets;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Pets;

internal sealed class PetPhotoRepository(FellakteDbContext db) : IPetPhotoRepository
{
    public Task<PetPhoto?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        db.PetPhotos
            .AsNoTracking()
            .SingleOrDefaultAsync(photo => photo.Id == id && photo.PetId == petId, cancellationToken);

    public async Task ReplaceAsync(Pet pet, PetPhoto? photo, CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);

        await db.PetPhotos.Where(old => old.PetId == pet.Id).ExecuteDeleteAsync(cancellationToken);
        if (photo is not null)
        {
            db.PetPhotos.Add(photo);
        }

        db.Pets.Update(pet);
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }
}
