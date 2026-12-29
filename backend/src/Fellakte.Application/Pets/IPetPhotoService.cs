using Fellakte.Domain.Pets;

namespace Fellakte.Application.Pets;

public interface IPetPhotoService
{
    Task<PetPhoto?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    /// <returns>The pet with its new photo, or <c>null</c> if the pet does not exist.</returns>
    Task<Pet?> ChangeAsync(Guid petId, byte[] content, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet does not exist.</returns>
    Task<bool> RemoveAsync(Guid petId, CancellationToken cancellationToken);
}
