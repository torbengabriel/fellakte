using Fellakte.Domain.Vaccinations;

namespace Fellakte.Api.Vaccinations;

public sealed record VaccinationRequest(
    string? Vaccine,
    DateOnly? VaccinatedOn,
    DateOnly? ValidUntil = null,
    string? Veterinarian = null,
    string? BatchNumber = null)
{
    public VaccinationDetails ToDetails() =>
        new(Vaccine, VaccinatedOn, ValidUntil, Veterinarian, BatchNumber);
}

public sealed record VaccinationResponse(
    Guid Id,
    Guid PetId,
    string Vaccine,
    DateOnly VaccinatedOn,
    DateOnly? ValidUntil,
    string? Veterinarian,
    string? BatchNumber)
{
    public static VaccinationResponse From(Vaccination vaccination) =>
        new(vaccination.Id, vaccination.PetId, vaccination.Vaccine, vaccination.VaccinatedOn,
            vaccination.ValidUntil, vaccination.Veterinarian, vaccination.BatchNumber);
}
