using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

public interface IAppointmentRepository
{
    /// <summary>Returns the appointments of one pet, or of all pets, in the order of time.</summary>
    Task<IReadOnlyList<AppointmentWithPhotos>> ListAsync(Guid? petId, CancellationToken cancellationToken);

    Task<AppointmentWithPhotos?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    Task AddAsync(Appointment appointment, CancellationToken cancellationToken);

    Task UpdateAsync(Appointment appointment, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such appointment.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken);
}
