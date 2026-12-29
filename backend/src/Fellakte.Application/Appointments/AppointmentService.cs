using Fellakte.Application.Pets;
using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

public sealed class AppointmentService(IAppointmentRepository appointments, IPetRepository pets)
    : IAppointmentService
{
    public Task<IReadOnlyList<AppointmentWithPhotos>> ListAllAsync(CancellationToken cancellationToken) =>
        appointments.ListAsync(petId: null, cancellationToken);

    public async Task<IReadOnlyList<AppointmentWithPhotos>?> ListAsync(
        Guid petId, CancellationToken cancellationToken) =>
        await PetExistsAsync(petId, cancellationToken)
            ? await appointments.ListAsync(petId, cancellationToken)
            : null;

    public Task<AppointmentWithPhotos?> FindAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        appointments.FindAsync(petId, id, cancellationToken);

    public async Task<AppointmentWithPhotos?> CreateAsync(
        Guid petId, AppointmentDetails details, CancellationToken cancellationToken)
    {
        if (!await PetExistsAsync(petId, cancellationToken))
        {
            return null;
        }

        var appointment = Appointment.Create(petId, details);
        await appointments.AddAsync(appointment, cancellationToken);
        return new AppointmentWithPhotos(appointment, []);
    }

    public async Task<AppointmentWithPhotos?> UpdateAsync(
        Guid petId, Guid id, AppointmentDetails details, CancellationToken cancellationToken)
    {
        var found = await appointments.FindAsync(petId, id, cancellationToken);
        if (found is null)
        {
            return null;
        }

        found.Appointment.Update(details);
        await appointments.UpdateAsync(found.Appointment, cancellationToken);
        return found;
    }

    public Task<bool> DeleteAsync(Guid petId, Guid id, CancellationToken cancellationToken) =>
        appointments.DeleteAsync(petId, id, cancellationToken);

    private async Task<bool> PetExistsAsync(Guid petId, CancellationToken cancellationToken) =>
        await pets.FindAsync(petId, cancellationToken) is not null;
}
