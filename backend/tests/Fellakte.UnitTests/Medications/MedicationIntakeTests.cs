using Fellakte.Domain.Common;
using Fellakte.Domain.Medications;

namespace Fellakte.UnitTests.Medications;

public class MedicationIntakeTests
{
    private static readonly DateOnly Start = new(2026, 6, 15);
    private static readonly DateOnly Today = Start.AddDays(5);
    private static readonly DateTimeOffset Now = new(2026, 6, 20, 6, 3, 0, TimeSpan.Zero);
    private static readonly TimeOnly Morning = new(8, 0);

    [Fact]
    public void Scheduled_dose_can_be_given()
    {
        var medication = EveryFourDays(Morning);

        var intake = MedicationIntake.Create(medication, Start.AddDays(4), Morning, Today, Now);

        Assert.Equal(medication.Id, intake.MedicationId);
        Assert.Equal(Start.AddDays(4), intake.Date);
        Assert.Equal(Morning, intake.Time);
        Assert.Equal(Now, intake.GivenAt);
    }

    [Fact]
    public void Dose_without_time_can_be_given() =>
        Assert.Null(MedicationIntake.Create(EveryFourDays(), Start, null, Today, Now).Time);

    [Fact]
    public void Dose_must_be_due_on_the_day() => AssertInvalid(EveryFourDays(Morning), Start.AddDays(3), Morning, "date");

    [Fact]
    public void Dose_must_not_be_in_the_future() =>
        AssertInvalid(EveryFourDays(Morning), Start.AddDays(8), Morning, "date");

    [Fact]
    public void Time_must_be_part_of_the_plan()
    {
        AssertInvalid(EveryFourDays(Morning), Start, new TimeOnly(9, 0), "time");
        AssertInvalid(EveryFourDays(Morning), Start, null, "time");
        AssertInvalid(EveryFourDays(), Start, Morning, "time");
    }

    private static Medication EveryFourDays(params TimeOnly[] times) =>
        Medication.Create(
            Guid.NewGuid(),
            new MedicationDetails("Beispielmittel", DosageForm.Tablet, 0.25m, DoseUnit.Piece, 4, times, Start, null));

    private static void AssertInvalid(Medication medication, DateOnly date, TimeOnly? time, string field)
    {
        var exception = Assert.Throws<ValidationException>(
            () => MedicationIntake.Create(medication, date, time, Today, Now));
        Assert.Equal([field], exception.Errors.Keys);
    }
}
