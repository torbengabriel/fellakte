namespace Fellakte.Domain.Vaccinations;

/// <summary>The editable data of a vaccination, not yet validated.</summary>
public sealed record VaccinationDetails(
    string? Vaccine,
    DateOnly? VaccinatedOn,
    DateOnly? ValidUntil,
    string? Veterinarian,
    string? BatchNumber);
