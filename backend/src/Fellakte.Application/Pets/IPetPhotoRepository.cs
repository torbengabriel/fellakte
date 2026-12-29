using Fellakte.Domain.Pets;

namespace Fellakte.Application.Pets;

public interface IPetPhotoRepository
{
    Task<PetPhoto?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    /// <summary>Saves the pet with its new photo, or without one, and deletes the old photo.</summary>
    Task ReplaceAsync(Pet pet, PetPhoto? photo, CancellationToken cancellationToken);
}
