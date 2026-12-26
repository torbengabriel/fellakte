namespace Fellakte.Domain.Medications;

// Starts at 1 so that a missing value is never mistaken for a real unit.
public enum DoseUnit
{
    /// <summary>Countable things such as tablets, capsules or pipettes.</summary>
    Piece = 1,
    Drop,
    Milliliter,
    Milligram,
    Gram,

    /// <summary>For ointments and sprays that are not measured exactly.</summary>
    Application,
}
