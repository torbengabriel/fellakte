namespace Fellakte.Domain.Appointments;

/// <summary>The editable data of an appointment, not yet validated.</summary>
public sealed record AppointmentDetails(
    string? Reason,
    DateOnly? Date,
    TimeOnly? Time,
    string? Veterinarian,
    string? Notes);
