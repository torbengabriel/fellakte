using Fellakte.Application.Pets;
using Fellakte.Domain.Vaccinations;

namespace Fellakte.Application.Vaccinations;

public sealed class VaccinationService(
    IVaccinationRepository vaccinations, IPetRepository pets, TimeProvider clock) : IVaccinationService
{
    private DateOnly Today => DateOnly.FromDateTime(clock.GetUtcNow().UtcDateTime);

    public async Task<IReadOnlyList<Vaccination>?> ListAsync(Guid petId, CancellationToken cancellationToken) =>
        await PetExistsAsync(petId, cancellationToken)
            ? await vaccinations.ListAsync(petId, cancellationToken)
            : null;

    public Task<Vaccination?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        vaccinations.FindAsync(petId, id, cancellationToken);

    public async Task<Vaccination?> CreateAsync(
        Guid petId, VaccinationDetails details, CancellationToken cancellationToken)
    {
        if (!await PetExistsAsync(petId, cancellationToken))
        {
            return null;
        }

        var vaccination = Vaccination.Create(petId, details, Today);
        await vaccinations.AddAsync(vaccination, cancellationToken);
        return vaccination;
    }

    public async Task<Vaccination?> UpdateAsync(
        Guid petId, Guid id, VaccinationDetails details, CancellationToken cancellationToken)
    {
        var vaccination = await vaccinations.FindAsync(petId, id, cancellationToken);
        if (vaccination is null)
        {
            return null;
        }

        vaccination.Update(details, Today);
        await vaccinations.UpdateAsync(vaccination, cancellationToken);
        return vaccination;
    }

    public Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        vaccinations.DeleteAsync(petId, id, cancellationToken);

    private async Task<bool> PetExistsAsync(Guid petId, CancellationToken cancellationToken) =>
        await pets.FindAsync(petId, cancellationToken) is not null;
}
