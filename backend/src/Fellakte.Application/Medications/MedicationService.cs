using Fellakte.Application.Pets;
using Fellakte.Domain.Medications;

namespace Fellakte.Application.Medications;

public sealed class MedicationService(
    IMedicationRepository medications, IPetRepository pets) : IMedicationService
{
    public async Task<IReadOnlyList<Medication>?> ListAsync(Guid petId, CancellationToken cancellationToken) =>
        await PetExistsAsync(petId, cancellationToken)
            ? await medications.ListAsync(petId, cancellationToken)
            : null;

    public Task<Medication?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        medications.FindAsync(petId, id, cancellationToken);

    public async Task<Medication?> CreateAsync(
        Guid petId, MedicationDetails details, CancellationToken cancellationToken)
    {
        if (!await PetExistsAsync(petId, cancellationToken))
        {
            return null;
        }

        var medication = Medication.Create(petId, details);
        await medications.AddAsync(medication, cancellationToken);
        return medication;
    }

    public async Task<Medication?> UpdateAsync(
        Guid petId, Guid id, MedicationDetails details, CancellationToken cancellationToken)
    {
        var medication = await medications.FindAsync(petId, id, cancellationToken);
        if (medication is null)
        {
            return null;
        }

        medication.Update(details);
        await medications.UpdateAsync(medication, cancellationToken);
        return medication;
    }

    public Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        medications.DeleteAsync(petId, id, cancellationToken);

    private async Task<bool> PetExistsAsync(Guid petId, CancellationToken cancellationToken) =>
        await pets.FindAsync(petId, cancellationToken) is not null;
}
