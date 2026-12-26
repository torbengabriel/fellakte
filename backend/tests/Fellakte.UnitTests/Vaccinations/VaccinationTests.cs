using Fellakte.Domain.Common;
using Fellakte.Domain.Vaccinations;

namespace Fellakte.UnitTests.Vaccinations;

public class VaccinationTests
{
    private static readonly Guid PetId = Guid.NewGuid();
    private static readonly DateOnly Today = new(2026, 6, 15);

    private static readonly VaccinationDetails Rabies =
        new("Tollwut", new DateOnly(2026, 3, 1), new DateOnly(2029, 3, 1), "Dr. Sommer", "A123B");

    [Fact]
    public void Create_takes_over_all_details()
    {
        var vaccination = Vaccination.Create(PetId, Rabies, Today);

        Assert.NotEqual(Guid.Empty, vaccination.Id);
        Assert.Equal(PetId, vaccination.PetId);
        Assert.Equal("Tollwut", vaccination.Vaccine);
        Assert.Equal(new DateOnly(2026, 3, 1), vaccination.VaccinatedOn);
        Assert.Equal(new DateOnly(2029, 3, 1), vaccination.ValidUntil);
        Assert.Equal("Dr. Sommer", vaccination.Veterinarian);
        Assert.Equal("A123B", vaccination.BatchNumber);
    }

    [Fact]
    public void Only_vaccine_and_date_are_required()
    {
        var vaccination = Vaccination.Create(
            PetId, new VaccinationDetails(" Tollwut ", Today, null, " ", ""), Today);

        Assert.Equal("Tollwut", vaccination.Vaccine);
        Assert.Null(vaccination.ValidUntil);
        Assert.Null(vaccination.Veterinarian);
        Assert.Null(vaccination.BatchNumber);
    }

    [Fact]
    public void Missing_required_fields_are_reported_together() =>
        AssertInvalid(new VaccinationDetails(" ", null, null, null, null), "vaccine", "vaccinatedOn");

    [Fact]
    public void Vaccination_must_not_be_in_the_future() =>
        AssertInvalid(Rabies with { VaccinatedOn = Today.AddDays(1) }, "vaccinatedOn");

    [Theory]
    [InlineData(0)]
    [InlineData(-1)]
    public void Validity_must_end_after_the_vaccination(int days) =>
        AssertInvalid(Rabies with { ValidUntil = Rabies.VaccinatedOn!.Value.AddDays(days) }, "validUntil");

    [Fact]
    public void Texts_have_a_maximum_length() =>
        AssertInvalid(
            Rabies with
            {
                Vaccine = new string('a', Vaccination.MaxVaccineLength + 1),
                Veterinarian = new string('a', Vaccination.MaxVeterinarianLength + 1),
                BatchNumber = new string('a', Vaccination.MaxBatchNumberLength + 1),
            },
            "vaccine", "veterinarian", "batchNumber");

    [Fact]
    public void Invalid_update_leaves_the_vaccination_unchanged()
    {
        var vaccination = Vaccination.Create(PetId, Rabies, Today);

        Assert.Throws<ValidationException>(
            () => vaccination.Update(Rabies with { Vaccine = "Staupe", VaccinatedOn = null }, Today));

        Assert.Equal("Tollwut", vaccination.Vaccine);
    }

    private static void AssertInvalid(VaccinationDetails details, params string[] fields)
    {
        var exception = Assert.Throws<ValidationException>(() => Vaccination.Create(PetId, details, Today));
        Assert.Equal(fields, exception.Errors.Keys);
    }
}
