using Fellakte.Domain.Pets;

namespace Fellakte.Application.Pets;

public sealed class PetPhotoService(IPetRepository pets, IPetPhotoRepository photos) : IPetPhotoService
{
    public Task<PetPhoto?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        photos.FindAsync(petId, id, cancellationToken);

    public async Task<Pet?> ChangeAsync(Guid petId, byte[] content, CancellationToken cancellationToken)
    {
        var pet = await pets.FindAsync(petId, cancellationToken);
        if (pet is null)
        {
            return null;
        }

        var photo = pet.ChangePhoto(content);
        await photos.ReplaceAsync(pet, photo, cancellationToken);
        return pet;
    }

    public async Task<bool> RemoveAsync(Guid petId, CancellationToken cancellationToken)
    {
        var pet = await pets.FindAsync(petId, cancellationToken);
        if (pet is null)
        {
            return false;
        }

        pet.RemovePhoto();
        await photos.ReplaceAsync(pet, photo: null, cancellationToken);
        return true;
    }
}
