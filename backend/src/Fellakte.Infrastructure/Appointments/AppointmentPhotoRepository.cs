using Fellakte.Application.Appointments;
using Fellakte.Domain.Appointments;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Appointments;

internal sealed class AppointmentPhotoRepository(FellakteDbContext db) : IAppointmentPhotoRepository
{
    public Task<AppointmentPhoto?> FindAsync(
        Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken) =>
        Query(petId, appointmentId, id).AsNoTracking().SingleOrDefaultAsync(cancellationToken);

    public async Task AddAsync(AppointmentPhoto photo, CancellationToken cancellationToken)
    {
        db.AppointmentPhotos.Add(photo);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(
        Guid petId, Guid appointmentId, Guid id, CancellationToken cancellationToken) =>
        await Query(petId, appointmentId, id).ExecuteDeleteAsync(cancellationToken) > 0;

    private IQueryable<AppointmentPhoto> Query(Guid petId, Guid appointmentId, Guid id) =>
        db.AppointmentPhotos.Where(photo =>
            photo.Id == id
            && photo.AppointmentId == appointmentId
            && db.Appointments.Any(appointment => appointment.Id == appointmentId && appointment.PetId == petId));
}
