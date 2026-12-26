using Fellakte.Domain.Pets;
using Microsoft.EntityFrameworkCore;

namespace Fellakte.Infrastructure.Persistence;

public sealed class FellakteDbContext(DbContextOptions<FellakteDbContext> options) : DbContext(options)
{
    public DbSet<Pet> Pets => Set<Pet>();

    protected override void OnModelCreating(ModelBuilder modelBuilder) =>
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(FellakteDbContext).Assembly);
}
