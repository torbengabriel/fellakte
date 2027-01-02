using Fellakte.Application.Appointments;
using Fellakte.Domain.Appointments;

namespace Fellakte.Api.Appointments;

public sealed record AppointmentRequest(
    string? Reason,
    DateOnly? Date,
    TimeOnly? Time = null,
    string? Veterinarian = null,
    string? Notes = null)
{
    public AppointmentDetails ToDetails() => new(Reason, Date, Time, Veterinarian, Notes);
}

public sealed record AppointmentResponse(
    Guid Id,
    Guid PetId,
    string Reason,
    DateOnly Date,
    TimeOnly? Time,
    string? Veterinarian,
    string? Notes,
    IReadOnlyList<Guid> PhotoIds)
{
    public static AppointmentResponse From(AppointmentWithPhotos item) =>
        new(item.Appointment.Id, item.Appointment.PetId, item.Appointment.Reason, item.Appointment.Date,
            item.Appointment.Time, item.Appointment.Veterinarian, item.Appointment.Notes, item.PhotoIds);
}

public sealed record AppointmentPhotoResponse(Guid Id);
