using Fellakte.Domain.Appointments;

namespace Fellakte.Application.Appointments;

/// <param name="PhotoIds">The photos in the order they were added. Their content is loaded separately.</param>
public sealed record AppointmentWithPhotos(Appointment Appointment, IReadOnlyList<Guid> PhotoIds);
