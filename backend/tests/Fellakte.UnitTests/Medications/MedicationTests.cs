using Fellakte.Domain.Common;
using Fellakte.Domain.Medications;

namespace Fellakte.UnitTests.Medications;

public class MedicationTests
{
    private static readonly Guid PetId = Guid.NewGuid();
    private static readonly DateOnly Start = new(2026, 6, 15);

    private static readonly MedicationDetails QuarterTabletEveryFourDays =
        new("Beispielmittel", DosageForm.Tablet, 0.25m, DoseUnit.Piece, 4, [new TimeOnly(8, 0)], Start, Start.AddDays(28));

    [Fact]
    public void Create_takes_over_all_details()
    {
        var medication = Medication.Create(PetId, QuarterTabletEveryFourDays);

        Assert.NotEqual(Guid.Empty, medication.Id);
        Assert.Equal(PetId, medication.PetId);
        Assert.Equal("Beispielmittel", medication.Name);
        Assert.Equal(DosageForm.Tablet, medication.Form);
        Assert.Equal(0.25m, medication.DoseAmount);
        Assert.Equal(DoseUnit.Piece, medication.DoseUnit);
        Assert.Equal(4, medication.IntervalDays);
        Assert.Equal([new TimeOnly(8, 0)], medication.Times);
        Assert.Equal(Start, medication.StartsOn);
        Assert.Equal(Start.AddDays(28), medication.EndsOn);
    }

    [Theory]
    [InlineData(-4, false)]
    [InlineData(0, true)]
    [InlineData(1, false)]
    [InlineData(3, false)]
    [InlineData(4, true)]
    [InlineData(8, true)]
    [InlineData(28, true)]
    [InlineData(32, false)]
    public void Is_due_every_four_days_from_start_to_end(int daysAfterStart, bool expected)
    {
        var medication = Medication.Create(PetId, QuarterTabletEveryFourDays);

        Assert.Equal(expected, medication.IsDueOn(Start.AddDays(daysAfterStart)));
    }

    [Fact]
    public void Daily_medication_without_end_is_always_due()
    {
        var medication = Medication.Create(
            PetId, QuarterTabletEveryFourDays with { IntervalDays = 1, EndsOn = null });

        Assert.All(Enumerable.Range(0, 400), day => Assert.True(medication.IsDueOn(Start.AddDays(day))));
    }

    [Fact]
    public void Times_and_end_are_optional()
    {
        var medication = Medication.Create(PetId, QuarterTabletEveryFourDays with { Times = null, EndsOn = null });

        Assert.Empty(medication.Times);
        Assert.Null(medication.EndsOn);
    }

    [Fact]
    public void Times_are_sorted_without_duplicates()
    {
        TimeOnly morning = new(8, 0), evening = new(20, 0);

        var medication = Medication.Create(
            PetId, QuarterTabletEveryFourDays with { Times = [evening, morning, evening] });

        Assert.Equal([morning, evening], medication.Times);
    }

    [Fact]
    public void Missing_required_fields_are_reported_together() =>
        AssertInvalid(new MedicationDetails(" ", default, null, default, null, null, null, null),
            "name", "form", "doseAmount", "doseUnit", "intervalDays", "startsOn");

    [Theory]
    [InlineData("0")]
    [InlineData("-0.25")]
    [InlineData("10000.001")]
    [InlineData("0.3333")]
    public void Invalid_dose_is_rejected(string amount) =>
        AssertInvalid(
            QuarterTabletEveryFourDays with
            {
                DoseAmount = decimal.Parse(amount, System.Globalization.CultureInfo.InvariantCulture),
            },
            "doseAmount");

    [Theory]
    [InlineData(0)]
    [InlineData(-1)]
    [InlineData(366)]
    public void Invalid_interval_is_rejected(int days) =>
        AssertInvalid(QuarterTabletEveryFourDays with { IntervalDays = days }, "intervalDays");

    [Fact]
    public void Plan_can_end_on_the_first_day_but_not_before()
    {
        Medication.Create(PetId, QuarterTabletEveryFourDays with { EndsOn = Start });

        AssertInvalid(QuarterTabletEveryFourDays with { EndsOn = Start.AddDays(-1) }, "endsOn");
    }

    [Fact]
    public void Name_has_a_maximum_length() =>
        AssertInvalid(
            QuarterTabletEveryFourDays with { Name = new string('a', Medication.MaxNameLength + 1) }, "name");

    [Fact]
    public void Invalid_update_leaves_the_medication_unchanged()
    {
        var medication = Medication.Create(PetId, QuarterTabletEveryFourDays);

        Assert.Throws<ValidationException>(
            () => medication.Update(QuarterTabletEveryFourDays with { DoseAmount = 2, IntervalDays = 0 }));

        Assert.Equal(0.25m, medication.DoseAmount);
    }

    private static void AssertInvalid(MedicationDetails details, params string[] fields)
    {
        var exception = Assert.Throws<ValidationException>(() => Medication.Create(PetId, details));
        Assert.Equal(fields, exception.Errors.Keys);
    }
}
