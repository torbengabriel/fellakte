using Fellakte.Domain.Appointments;
using Fellakte.Domain.Common;

namespace Fellakte.UnitTests.Appointments;

public class AppointmentTests
{
    private static readonly byte[] Jpeg = [0xFF, 0xD8, 0xFF, 1];

    private static readonly AppointmentDetails Checkup =
        new("Kontrolle", new DateOnly(2026, 6, 20), new TimeOnly(10, 30), "Dr. Sommer", "Nüchtern kommen");

    [Fact]
    public void Create_takes_over_all_details()
    {
        var petId = Guid.NewGuid();

        var appointment = Appointment.Create(petId, Checkup);

        Assert.NotEqual(Guid.Empty, appointment.Id);
        Assert.Equal(petId, appointment.PetId);
        Assert.Equal("Kontrolle", appointment.Reason);
        Assert.Equal(new DateOnly(2026, 6, 20), appointment.Date);
        Assert.Equal(new TimeOnly(10, 30), appointment.Time);
        Assert.Equal("Dr. Sommer", appointment.Veterinarian);
        Assert.Equal("Nüchtern kommen", appointment.Notes);
    }

    [Fact]
    public void Only_reason_and_date_are_required()
    {
        AssertInvalid(new AppointmentDetails(" ", null, null, null, null), "reason", "date");

        var appointment = Create(new AppointmentDetails(" Kontrolle ", Checkup.Date, null, " ", ""));

        Assert.Equal("Kontrolle", appointment.Reason);
        Assert.Null(appointment.Time);
        Assert.Null(appointment.Veterinarian);
        Assert.Null(appointment.Notes);
    }

    [Fact]
    public void Texts_have_a_maximum_length() =>
        AssertInvalid(
            Checkup with
            {
                Reason = new string('a', Appointment.MaxReasonLength + 1),
                Veterinarian = new string('a', Appointment.MaxVeterinarianLength + 1),
                Notes = new string('a', Appointment.MaxNotesLength + 1),
            },
            "reason", "veterinarian", "notes");

    [Fact]
    public void Invalid_update_leaves_the_appointment_unchanged()
    {
        var appointment = Create(Checkup);

        Assert.Throws<ValidationException>(() => appointment.Update(Checkup with { Reason = "Impfung", Date = null }));

        Assert.Equal("Kontrolle", appointment.Reason);
    }

    [Fact]
    public void Number_of_photos_is_limited()
    {
        var appointment = Create(Checkup);

        var photo = appointment.AddPhoto(Jpeg, Appointment.MaxPhotos - 1);

        Assert.Equal(appointment.Id, photo.AppointmentId);
        Assert.Equal("image/jpeg", photo.ContentType);
        Assert.Throws<ValidationException>(() => appointment.AddPhoto(Jpeg, Appointment.MaxPhotos));
    }

    private static Appointment Create(AppointmentDetails details) => Appointment.Create(Guid.NewGuid(), details);

    private static void AssertInvalid(AppointmentDetails details, params string[] fields)
    {
        var exception = Assert.Throws<ValidationException>(() => Create(details));
        Assert.Equal(fields, exception.Errors.Keys);
    }
}
