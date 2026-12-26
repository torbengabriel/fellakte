using Fellakte.Domain.Medications;

namespace Fellakte.Application.Medications;

public interface IMedicationIntakeRepository
{
    /// <summary>Stores the intake. Does nothing if the same dose is already recorded.</summary>
    Task AddAsync(MedicationIntake intake, CancellationToken cancellationToken);

    /// <summary>Removes the intake. Does nothing if the dose is not recorded.</summary>
    Task DeleteAsync(Guid medicationId, DateOnly date, TimeOnly? time, CancellationToken cancellationToken);
}
