using Fellakte.Domain.Vaccinations;

namespace Fellakte.Application.Vaccinations;

public interface IVaccinationRepository
{
    /// <summary>Returns the vaccinations of a pet, newest first.</summary>
    Task<IReadOnlyList<Vaccination>> ListAsync(Guid petId, CancellationToken cancellationToken);

    Task<Vaccination?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    Task AddAsync(Vaccination vaccination, CancellationToken cancellationToken);

    Task UpdateAsync(Vaccination vaccination, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such vaccination.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken);
}
