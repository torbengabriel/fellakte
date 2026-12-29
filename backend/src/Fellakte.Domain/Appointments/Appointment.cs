using Fellakte.Domain.Common;

namespace Fellakte.Domain.Appointments;

/// <summary>A visit to the vet, planned or in the past.</summary>
public sealed class Appointment
{
    public const int MaxReasonLength = 100;
    public const int MaxVeterinarianLength = 100;
    public const int MaxNotesLength = 4000;
    public const int MaxPhotos = 10;

    private Appointment(Guid id, Guid petId)
    {
        Id = id;
        PetId = petId;
    }

    public Guid Id { get; }
    public Guid PetId { get; }
    public string Reason { get; private set; } = string.Empty;
    public DateOnly Date { get; private set; }
    public TimeOnly? Time { get; private set; }
    public string? Veterinarian { get; private set; }
    public string? Notes { get; private set; }

    public static Appointment Create(Guid petId, AppointmentDetails details)
    {
        var appointment = new Appointment(Guid.CreateVersion7(), petId);
        appointment.Update(details);
        return appointment;
    }

    /// <exception cref="ValidationException">The details are invalid. The appointment stays unchanged.</exception>
    public void Update(AppointmentDetails details)
    {
        var normalized = Normalize(details);
        Validate(normalized);

        Reason = normalized.Reason!;
        Date = normalized.Date!.Value;
        Time = normalized.Time;
        Veterinarian = normalized.Veterinarian;
        Notes = normalized.Notes;
    }

    /// <param name="photoCount">How many photos the appointment has already.</param>
    /// <exception cref="ValidationException">The content is not a usable picture, or there are too many.</exception>
    public AppointmentPhoto AddPhoto(byte[] content, int photoCount)
    {
        if (photoCount >= MaxPhotos)
        {
            var errors = new ValidationErrors();
            errors.Add("photo", $"An appointment must not have more than {MaxPhotos} photos.");
            errors.ThrowIfAny();
        }

        return AppointmentPhoto.Create(Id, content);
    }

    private static AppointmentDetails Normalize(AppointmentDetails details) => details with
    {
        Reason = details.Reason.TrimToNull(),
        Veterinarian = details.Veterinarian.TrimToNull(),
        Notes = details.Notes.TrimToNull(),
    };

    private static void Validate(AppointmentDetails details)
    {
        var errors = new ValidationErrors();

        if (details.Reason is null)
        {
            errors.Add("reason", "Reason is required.");
        }

        errors.AddIfTooLong("reason", "Reason", details.Reason, MaxReasonLength);

        if (details.Date is null)
        {
            errors.Add("date", "Date is required.");
        }

        errors.AddIfTooLong("veterinarian", "Veterinarian", details.Veterinarian, MaxVeterinarianLength);
        errors.AddIfTooLong("notes", "Notes", details.Notes, MaxNotesLength);

        errors.ThrowIfAny();
    }
}
