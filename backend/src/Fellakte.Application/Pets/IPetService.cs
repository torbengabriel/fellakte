using Fellakte.Domain.Pets;

namespace Fellakte.Application.Pets;

public interface IPetService
{
    Task<IReadOnlyList<Pet>> ListAsync(CancellationToken cancellationToken);

    Task<Pet?> FindAsync(Guid id, CancellationToken cancellationToken);

    Task<Pet> CreateAsync(PetDetails details, CancellationToken cancellationToken);

    /// <returns>The updated pet, or <c>null</c> if it does not exist.</returns>
    Task<Pet?> UpdateAsync(Guid id, PetDetails details, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet does not exist.</returns>
    Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken);
}
