using Fellakte.Domain.Medications;

namespace Fellakte.Application.Medications;

public interface IMedicationService
{
    /// <returns>The medications, sorted by name, or <c>null</c> if the pet does not exist.</returns>
    Task<IReadOnlyList<Medication>?> ListAsync(Guid petId, CancellationToken cancellationToken);

    Task<Medication?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    /// <returns>The new medication, or <c>null</c> if the pet does not exist.</returns>
    Task<Medication?> CreateAsync(Guid petId, MedicationDetails details, CancellationToken cancellationToken);

    /// <returns>The updated medication, or <c>null</c> if the pet has no such medication.</returns>
    Task<Medication?> UpdateAsync(
        Guid petId, Guid id, MedicationDetails details, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such medication.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken);
}
