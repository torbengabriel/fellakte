using Fellakte.Domain.Appointments;
using Fellakte.Domain.Medications;
using Fellakte.Domain.Pets;
using Fellakte.Domain.Vaccinations;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Persistence;

public sealed class FellakteDbContext(DbContextOptions<FellakteDbContext> options) : DbContext(options)
{
    public DbSet<Pet> Pets => Set<Pet>();
    public DbSet<PetPhoto> PetPhotos => Set<PetPhoto>();
    public DbSet<Appointment> Appointments => Set<Appointment>();
    public DbSet<AppointmentPhoto> AppointmentPhotos => Set<AppointmentPhoto>();
    public DbSet<Medication> Medications => Set<Medication>();
    public DbSet<MedicationIntake> MedicationIntakes => Set<MedicationIntake>();
    public DbSet<Vaccination> Vaccinations => Set<Vaccination>();

    protected override void OnModelCreating(ModelBuilder modelBuilder) =>
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(FellakteDbContext).Assembly);
}
