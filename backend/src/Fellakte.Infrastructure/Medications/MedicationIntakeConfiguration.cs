using Fellakte.Domain.Medications;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Medications;

internal sealed class MedicationIntakeConfiguration : IEntityTypeConfiguration<MedicationIntake>
{
    public void Configure(EntityTypeBuilder<MedicationIntake> builder)
    {
        builder.ToTable("medication_intakes");

        builder.HasKey(intake => intake.Id);
        builder.Property(intake => intake.Id).HasColumnName("id").ValueGeneratedNever();
        builder.Property(intake => intake.MedicationId).HasColumnName("medication_id");
        builder.Property(intake => intake.Date).HasColumnName("date");
        builder.Property(intake => intake.Time).HasColumnName("time");
        builder.Property(intake => intake.GivenAt).HasColumnName("given_at");

        builder.HasOne<Medication>()
            .WithMany()
            .HasForeignKey(intake => intake.MedicationId)
            .OnDelete(DeleteBehavior.Cascade);

        // A dose can only be given once, also if the plan has no times.
        builder.HasIndex(intake => new { intake.MedicationId, intake.Date, intake.Time })
            .IsUnique()
            .AreNullsDistinct(false);
    }
}
