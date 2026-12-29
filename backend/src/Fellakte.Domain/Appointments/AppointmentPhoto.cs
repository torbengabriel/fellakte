using Fellakte.Domain.Common;

namespace Fellakte.Domain.Appointments;

/// <summary>A picture that belongs to an appointment, e.g. of a report or a prescription.</summary>
public sealed class AppointmentPhoto
{
    private AppointmentPhoto(Guid id, Guid appointmentId, byte[] content, string contentType)
    {
        Id = id;
        AppointmentId = appointmentId;
        Content = content;
        ContentType = contentType;
    }

    public Guid Id { get; }
    public Guid AppointmentId { get; }
    public byte[] Content { get; }
    public string ContentType { get; }

    /// <exception cref="ValidationException">The content is too large or not a supported picture.</exception>
    internal static AppointmentPhoto Create(Guid appointmentId, byte[] content) =>
        new(Guid.CreateVersion7(), appointmentId, content, Picture.Validate(content));
}
