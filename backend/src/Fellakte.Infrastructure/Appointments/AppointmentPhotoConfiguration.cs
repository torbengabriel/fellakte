using Fellakte.Domain.Appointments;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Appointments;

internal sealed class AppointmentPhotoConfiguration : IEntityTypeConfiguration<AppointmentPhoto>
{
    public void Configure(EntityTypeBuilder<AppointmentPhoto> builder)
    {
        builder.ToTable("appointment_photos");

        builder.HasKey(photo => photo.Id);
        builder.Property(photo => photo.Id).HasColumnName("id").ValueGeneratedNever();
        builder.Property(photo => photo.AppointmentId).HasColumnName("appointment_id");
        builder.Property(photo => photo.Content).HasColumnName("content");
        builder.Property(photo => photo.ContentType).HasColumnName("content_type").HasMaxLength(20);

        builder.HasOne<Appointment>()
            .WithMany()
            .HasForeignKey(photo => photo.AppointmentId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
