using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

public interface IAppointmentPhotoRepository
{
    Task<AppointmentPhoto?> FindAsync(
        Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken);

    Task AddAsync(AppointmentPhoto photo, CancellationToken cancellationToken);

    /// <returns><c>false</c> if there is no such photo.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken);
}
