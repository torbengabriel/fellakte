using Fellakte.Application.Common;
using Fellakte.Domain.Medications;

namespace Fellakte.Application.Medications;

public sealed class MedicationIntakeService(
    IMedicationRepository medications, IMedicationIntakeRepository intakes, TimeProvider clock)
    : IMedicationIntakeService
{
    public async Task<bool> MarkAsGivenAsync(
        Guid petId, Guid medicationId, DateOnly date, TimeOnly? time, CancellationToken cancellationToken)
    {
        var medication = await medications.FindAsync(petId, medicationId, cancellationToken);
        if (medication is null)
        {
            return false;
        }

        var intake = MedicationIntake.Create(medication, date, time, clock.GetToday(), clock.GetUtcNow());
        await intakes.AddAsync(intake, cancellationToken);
        return true;
    }

    public async Task<bool> UndoAsync(
        Guid petId, Guid medicationId, DateOnly date, TimeOnly? time, CancellationToken cancellationToken)
    {
        if (await medications.FindAsync(petId, medicationId, cancellationToken) is null)
        {
            return false;
        }

        await intakes.DeleteAsync(medicationId, date, time, cancellationToken);
        return true;
    }
}
