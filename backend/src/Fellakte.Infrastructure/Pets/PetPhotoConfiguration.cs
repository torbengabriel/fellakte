using Fellakte.Domain.Pets;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Fellakte.Infrastructure.Pets;

// A table of its own, so that listing pets does not load the pictures.
internal sealed class PetPhotoConfiguration : IEntityTypeConfiguration<PetPhoto>
{
    public void Configure(EntityTypeBuilder<PetPhoto> builder)
    {
        builder.ToTable("pet_photos");

        builder.HasKey(photo => photo.Id);
        builder.Property(photo => photo.Id).HasColumnName("id").ValueGeneratedNever();
        builder.Property(photo => photo.PetId).HasColumnName("pet_id");
        builder.Property(photo => photo.Content).HasColumnName("content");
        builder.Property(photo => photo.ContentType).HasColumnName("content_type").HasMaxLength(20);

        builder.HasOne<Pet>()
            .WithMany()
            .HasForeignKey(photo => photo.PetId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
