using Fellakte.Domain.Pets;
using Fellakte.Domain.Vaccinations;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Vaccinations;

internal sealed class VaccinationConfiguration : IEntityTypeConfiguration<Vaccination>
{
    public void Configure(EntityTypeBuilder<Vaccination> builder)
    {
        builder.ToTable("vaccinations");

        builder.HasKey(vaccination => vaccination.Id);
        builder.Property(vaccination => vaccination.Id).HasColumnName("id").ValueGeneratedNever();
        builder.Property(vaccination => vaccination.PetId).HasColumnName("pet_id");

        // Deleting a pet also deletes its vaccination record.
        builder.HasOne<Pet>()
            .WithMany()
            .HasForeignKey(vaccination => vaccination.PetId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.Property(vaccination => vaccination.Vaccine)
            .HasColumnName("vaccine")
            .HasMaxLength(Vaccination.MaxVaccineLength);
        builder.Property(vaccination => vaccination.VaccinatedOn).HasColumnName("vaccinated_on");
        builder.Property(vaccination => vaccination.ValidUntil).HasColumnName("valid_until");
        builder.Property(vaccination => vaccination.Veterinarian)
            .HasColumnName("veterinarian")
            .HasMaxLength(Vaccination.MaxVeterinarianLength);
        builder.Property(vaccination => vaccination.BatchNumber)
            .HasColumnName("batch_number")
            .HasMaxLength(Vaccination.MaxBatchNumberLength);
    }
}
