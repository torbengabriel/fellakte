using Fellakte.Domain.Pets;

namespace Fellakte.Application.Pets;

public interface IPetRepository
{
    /// <summary>Returns all pets, sorted by name.</summary>
    Task<IReadOnlyList<Pet>> ListAsync(CancellationToken cancellationToken);

    Task<Pet?> FindAsync(Guid id, CancellationToken cancellationToken);

    Task AddAsync(Pet pet, CancellationToken cancellationToken);

    Task UpdateAsync(Pet pet, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet does not exist.</returns>
    Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken);
}
