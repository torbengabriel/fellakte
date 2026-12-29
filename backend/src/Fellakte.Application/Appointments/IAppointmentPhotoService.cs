using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

public interface IAppointmentPhotoService
{
    Task<AppointmentPhoto?> FindAsync(
        Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken);

    /// <returns>The new photo, or <c>null</c> if the pet has no such appointment.</returns>
    Task<AppointmentPhoto?> AddAsync(
        Guid petId, Guid appointmentId, byte[] content, CancellationToken cancellationToken);

    /// <returns><c>false</c> if there is no such photo.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken);
}
