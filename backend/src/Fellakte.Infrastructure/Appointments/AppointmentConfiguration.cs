using Fellakte.Domain.Appointments;
using Fellakte.Domain.Pets;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Appointments;

internal sealed class AppointmentConfiguration : IEntityTypeConfiguration<Appointment>
{
    public void Configure(EntityTypeBuilder<Appointment> builder)
    {
        builder.ToTable("appointments");

        builder.HasKey(appointment => appointment.Id);
        builder.Property(appointment => appointment.Id).HasColumnName("id").ValueGeneratedNever();
        builder.Property(appointment => appointment.PetId).HasColumnName("pet_id");
        builder.Property(appointment => appointment.Reason)
            .HasColumnName("reason")
            .HasMaxLength(Appointment.MaxReasonLength);
        builder.Property(appointment => appointment.Date).HasColumnName("date");
        builder.Property(appointment => appointment.Time).HasColumnName("time");
        builder.Property(appointment => appointment.Veterinarian)
            .HasColumnName("veterinarian")
            .HasMaxLength(Appointment.MaxVeterinarianLength);
        builder.Property(appointment => appointment.Notes)
            .HasColumnName("notes")
            .HasMaxLength(Appointment.MaxNotesLength);

        // Deleting a pet also deletes its appointments.
        builder.HasOne<Pet>()
            .WithMany()
            .HasForeignKey(appointment => appointment.PetId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
