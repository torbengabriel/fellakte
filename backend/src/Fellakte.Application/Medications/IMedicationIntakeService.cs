namespace Fellakte.Application.Medications;

public interface IMedicationIntakeService
{
    /// <returns><c>false</c> if the pet has no such medication.</returns>
    Task<bool> MarkAsGivenAsync(
        Guid petId, Guid medicationId, DateOnly date, TimeOnly? time, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such medication.</returns>
    Task<bool> UndoAsync(
        Guid petId, Guid medicationId, DateOnly date, TimeOnly? time, CancellationToken cancellationToken);
}
