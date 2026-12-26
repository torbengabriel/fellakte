using Fellakte.Domain.Vaccinations;

namespace Fellakte.Application.Vaccinations;

public interface IVaccinationService
{
    /// <returns>The vaccinations, newest first, or <c>null</c> if the pet does not exist.</returns>
    Task<IReadOnlyList<Vaccination>?> ListAsync(Guid petId, CancellationToken cancellationToken);

    Task<Vaccination?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    /// <returns>The new vaccination, or <c>null</c> if the pet does not exist.</returns>
    Task<Vaccination?> CreateAsync(Guid petId, VaccinationDetails details, CancellationToken cancellationToken);

    /// <returns>The updated vaccination, or <c>null</c> if the pet has no such vaccination.</returns>
    Task<Vaccination?> UpdateAsync(
        Guid petId, Guid id, VaccinationDetails details, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such vaccination.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken);
}
