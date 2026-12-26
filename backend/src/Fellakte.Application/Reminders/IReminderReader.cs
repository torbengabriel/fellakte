using Fellakte.Domain.Medications;
using Fellakte.Domain.Vaccinations;

namespace Fellakte.Application.Reminders;

/// <summary>Reads the data of all pets that reminders are made of.</summary>
public interface IReminderReader
{
    /// <summary>Returns medications whose plan covers the day, whether a dose is due on it or not.</summary>
    Task<IReadOnlyList<Medication>> ListActiveMedicationsAsync(DateOnly date, CancellationToken cancellationToken);

    Task<IReadOnlyList<MedicationIntake>> ListIntakesAsync(DateOnly date, CancellationToken cancellationToken);

    Task<IReadOnlyList<Vaccination>> ListVaccinationsAsync(CancellationToken cancellationToken);
}
