using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

public interface IAppointmentService
{
    Task<IReadOnlyList<AppointmentWithPhotos>> ListAllAsync(CancellationToken cancellationToken);

    /// <returns>The appointments, or <c>null</c> if the pet does not exist.</returns>
    Task<IReadOnlyList<AppointmentWithPhotos>?> ListAsync(Guid petId, CancellationToken cancellationToken);

    Task<AppointmentWithPhotos?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken);

    /// <returns>The new appointment, or <c>null</c> if the pet does not exist.</returns>
    Task<AppointmentWithPhotos?> CreateAsync(
        Guid petId, AppointmentDetails details, CancellationToken cancellationToken);

    /// <returns>The updated appointment, or <c>null</c> if the pet has no such appointment.</returns>
    Task<AppointmentWithPhotos?> UpdateAsync(
        Guid petId, Guid id, AppointmentDetails details, CancellationToken cancellationToken);

    /// <returns><c>false</c> if the pet has no such appointment.</returns>
    Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken);
}
