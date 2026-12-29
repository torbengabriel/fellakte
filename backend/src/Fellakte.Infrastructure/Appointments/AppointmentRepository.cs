using Fellakte.Application.Appointments;
using Fellakte.Domain.Appointments;
using Fellakte.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Appointments;

internal sealed class AppointmentRepository(FellakteDbContext db) : IAppointmentRepository
{
    public async Task<IReadOnlyList<AppointmentWithPhotos>> ListAsync(
        Guid? petId, CancellationToken cancellationToken)
    {
        var query = db.Appointments
            .AsNoTracking()
            .Where(appointment => petId == null || appointment.PetId == petId);

        var appointments = await query
            .OrderBy(appointment => appointment.Date)
            .ThenBy(appointment => appointment.Time)
            .ThenBy(appointment => appointment.Id)
            .ToListAsync(cancellationToken);

        // Only the ids. The pictures themselves would be far too much.
        var photos = await db.AppointmentPhotos
            .Where(photo => query.Any(appointment => appointment.Id == photo.AppointmentId))
            .OrderBy(photo => photo.Id)
            .Select(photo => new { photo.Id, photo.AppointmentId })
            .ToListAsync(cancellationToken);
        var photoIds = photos.ToLookup(photo => photo.AppointmentId, photo => photo.Id);

        return
        [
            .. appointments.Select(appointment =>
                new AppointmentWithPhotos(appointment, [.. photoIds[appointment.Id]])),
        ];
    }

    public async Task<AppointmentWithPhotos?> FindAsync(
        Guid petId, Guid id, CancellationToken cancellationToken)
    {
        var appointment = await db.Appointments.SingleOrDefaultAsync(
            appointment => appointment.Id == id && appointment.PetId == petId, cancellationToken);
        if (appointment is null)
        {
            return null;
        }

        var photoIds = await db.AppointmentPhotos
            .Where(photo => photo.AppointmentId == id)
            .OrderBy(photo => photo.Id)
            .Select(photo => photo.Id)
            .ToListAsync(cancellationToken);
        return new AppointmentWithPhotos(appointment, photoIds);
    }

    public async Task AddAsync(Appointment appointment, CancellationToken cancellationToken)
    {
        db.Appointments.Add(appointment);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task UpdateAsync(Appointment appointment, CancellationToken cancellationToken)
    {
        db.Appointments.Update(appointment);
        await db.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        await db.Appointments
            .Where(appointment => appointment.Id == id && appointment.PetId == petId)
            .ExecuteDeleteAsync(cancellationToken) > 0;
}
