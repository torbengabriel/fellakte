using Fellakte.Domain.Medications;

namespace Fellakte.Application.Medications;

public interface IMedicationRepository
{
    /// <summary>Returns the medications of a pet, sorted by name.</summary>
    Task<IReadOnlyList<Medication>> ListAsync(Guid petId, CancellationToken cancellationToken);

    Task<Medication?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    Task AddAsync(Medication medication, CancellationToken cancellationToken);

    Task UpdateAsync(Medication medication, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such medication.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken);
}
