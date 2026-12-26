using Fellakte.Domain.Medications;
using Fellakte.Domain.Pets;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Medications;

internal sealed class MedicationConfiguration : IEntityTypeConfiguration<Medication>
{
    public void Configure(EntityTypeBuilder<Medication> builder)
    {
        builder.ToTable("medications");

        builder.HasKey(medication => medication.Id);
        builder.Property(medication => medication.Id).HasColumnName("id").ValueGeneratedNever();
        builder.Property(medication => medication.PetId).HasColumnName("pet_id");

        // Deleting a pet also deletes its medication plan.
        builder.HasOne<Pet>()
            .WithMany()
            .HasForeignKey(medication => medication.PetId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.Property(medication => medication.Name)
            .HasColumnName("name")
            .HasMaxLength(Medication.MaxNameLength)
            .UseCollation("de-x-icu");
        builder.Property(medication => medication.Form)
            .HasColumnName("form")
            .HasConversion<string>()
            .HasMaxLength(20);
        builder.Property(medication => medication.DoseAmount)
            .HasColumnName("dose_amount")
            .HasPrecision(8, Medication.MaxDoseDecimals);
        builder.Property(medication => medication.DoseUnit)
            .HasColumnName("dose_unit")
            .HasConversion<string>()
            .HasMaxLength(20);
        builder.Property(medication => medication.IntervalDays).HasColumnName("interval_days");
        builder.PrimitiveCollection(medication => medication.Times).HasColumnName("times");
        builder.Property(medication => medication.StartsOn).HasColumnName("starts_on");
        builder.Property(medication => medication.EndsOn).HasColumnName("ends_on");
    }
}
