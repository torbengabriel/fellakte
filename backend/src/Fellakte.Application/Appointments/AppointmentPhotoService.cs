using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

public sealed class AppointmentPhotoService(
    IAppointmentRepository appointments, IAppointmentPhotoRepository photos) : IAppointmentPhotoService
{
    public Task<AppointmentPhoto?> FindAsync(
        Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken) =>
        photos.FindAsync(petId, appointmentId, id, cancellationToken);

    public async Task<AppointmentPhoto?> AddAsync(
        Guid petId, Guid appointmentId, byte[] content, CancellationToken cancellationToken)
    {
        var found = await appointments.FindAsync(petId, appointmentId, cancellationToken);
        if (found is null)
        {
            return null;
        }

        var photo = found.Appointment.AddPhoto(content, found.PhotoIds.Count);
        await photos.AddAsync(photo, cancellationToken);
        return photo;
    }

    public Task<bool> DeleteAsync(
        Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken) =>
        photos.DeleteAsync(petId, appointmentId, id, cancellationToken);
}
