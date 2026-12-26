using Fellakte.Domain.Common;
using Fellakte.Domain.Pets;

namespace Fellakte.UnitTests.Pets;

public class PetTests
{
    private static readonly DateOnly Today = new(2026, 6, 15);

    private static readonly PetDetails Peppy =
        new("Peppy", Species.Dog, "Dackel", new DateOnly(2021, 5, 14), "276098101234567");

    [Fact]
    public void Create_takes_over_all_details()
    {
        var pet = Pet.Create(Peppy, Today);

        Assert.NotEqual(Guid.Empty, pet.Id);
        Assert.Equal("Peppy", pet.Name);
        Assert.Equal(Species.Dog, pet.Species);
        Assert.Equal("Dackel", pet.Breed);
        Assert.Equal(new DateOnly(2021, 5, 14), pet.DateOfBirth);
        Assert.Equal("276098101234567", pet.ChipNumber);
    }

    [Fact]
    public void Only_name_and_species_are_required()
    {
        var pet = Pet.Create(new PetDetails("Klara", Species.Cat, null, null, null), Today);

        Assert.Null(pet.Breed);
        Assert.Null(pet.DateOfBirth);
        Assert.Null(pet.ChipNumber);
    }

    [Fact]
    public void Input_is_cleaned_up()
    {
        var pet = Pet.Create(
            Peppy with { Name = "  Peppy ", Breed = "   ", ChipNumber = "276 0981 0123 4567" }, Today);

        Assert.Equal("Peppy", pet.Name);
        Assert.Null(pet.Breed);
        Assert.Equal("276098101234567", pet.ChipNumber);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void Name_is_required(string? name) => AssertInvalid(Peppy with { Name = name }, "name");

    [Fact]
    public void Name_has_a_maximum_length()
    {
        Pet.Create(Peppy with { Name = new string('a', Pet.MaxNameLength) }, Today);

        AssertInvalid(Peppy with { Name = new string('a', Pet.MaxNameLength + 1) }, "name");
    }

    [Fact]
    public void Species_is_required() => AssertInvalid(Peppy with { Species = default }, "species");

    [Fact]
    public void Breed_has_a_maximum_length() =>
        AssertInvalid(Peppy with { Breed = new string('a', Pet.MaxBreedLength + 1) }, "breed");

    [Fact]
    public void Pet_can_be_born_today_but_not_tomorrow()
    {
        Pet.Create(Peppy with { DateOfBirth = Today }, Today);

        AssertInvalid(Peppy with { DateOfBirth = Today.AddDays(1) }, "dateOfBirth");
    }

    [Theory]
    [InlineData("27609810123456")]
    [InlineData("2760981012345678")]
    [InlineData("27609810123456X")]
    public void Chip_number_must_have_15_digits(string chipNumber) =>
        AssertInvalid(Peppy with { ChipNumber = chipNumber }, "chipNumber");

    [Fact]
    public void All_errors_are_reported_at_once() =>
        AssertInvalid(new PetDetails(null, default, null, Today.AddDays(1), "1"),
            "name", "species", "dateOfBirth", "chipNumber");

    [Fact]
    public void Invalid_update_leaves_the_pet_unchanged()
    {
        var pet = Pet.Create(Peppy, Today);

        Assert.Throws<ValidationException>(
            () => pet.Update(Peppy with { Name = "Rex", ChipNumber = "1" }, Today));

        Assert.Equal("Peppy", pet.Name);
    }

    private static void AssertInvalid(PetDetails details, params string[] fields)
    {
        var exception = Assert.Throws<ValidationException>(() => Pet.Create(details, Today));
        Assert.Equal(fields, exception.Errors.Keys);
    }
}
