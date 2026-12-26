namespace Fellakte.Domain.Pets;

// Starts at 1 so that a missing value is never mistaken for a real species.
public enum Species
{
    Dog = 1,
    Cat,
    Bird,
    Reptile,
    Horse,
    Goat,
    SmallMammal,
    Fish,
    Exotic,
    Other,
}
