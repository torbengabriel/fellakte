namespace Fellakte.Domain.Medications;

// Starts at 1 so that a missing value is never mistaken for a real form.
public enum DosageForm
{
    Tablet = 1,
    Capsule,
    Drops,
    Liquid,
    Powder,
    Paste,
    Ointment,
    Spray,
    SpotOn,
    Injection,
    Other,
}
