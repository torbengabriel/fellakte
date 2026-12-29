using Fellakte.Domain.Pets;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Pets;

internal sealed class PetConfiguration : IEntityTypeConfiguration<Pet>
{
    public void Configure(EntityTypeBuilder<Pet> builder)
    {
        builder.ToTable("pets");

        builder.HasKey(pet => pet.Id);
        builder.Property(pet => pet.Id).HasColumnName("id").ValueGeneratedNever();

        // German collation, so that "Ömer" is listed next to "Oskar" and case is ignored.
        builder.Property(pet => pet.Name)
            .HasColumnName("name")
            .HasMaxLength(Pet.MaxNameLength)
            .UseCollation("de-x-icu");

        // Stored as text: readable, and independent of the order of the enum members.
        builder.Property(pet => pet.Species)
            .HasColumnName("species")
            .HasConversion<string>()
            .HasMaxLength(20);

        builder.Property(pet => pet.Breed).HasColumnName("breed").HasMaxLength(Pet.MaxBreedLength);
        builder.Property(pet => pet.DateOfBirth).HasColumnName("date_of_birth");
        builder.Property(pet => pet.ChipNumber).HasColumnName("chip_number").HasMaxLength(Pet.ChipNumberLength);
        builder.Property(pet => pet.PhotoId).HasColumnName("photo_id");
    }
}
