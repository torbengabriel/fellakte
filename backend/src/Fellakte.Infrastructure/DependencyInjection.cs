using Fellakte.Application.Medications;
using Fellakte.Application.Pets;
using Fellakte.Application.Reminders;
using Fellakte.Application.Vaccinations;
using Fellakte.Infrastructure.Medications;
using Fellakte.Infrastructure.Persistence;
using Fellakte.Infrastructure.Pets;
using Fellakte.Infrastructure.Reminders;
using Fellakte.Infrastructure.Vaccinations;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Fellakte.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services)
    {
        services.AddDbContext<FellakteDbContext>((provider, options) =>
        {
            var connectionString = provider.GetRequiredService<IConfiguration>().GetConnectionString("Default")
                ?? throw new InvalidOperationException("Connection string 'Default' is missing.");
            options.UseNpgsql(connectionString);
        });

        services.AddHealthChecks().AddDbContextCheck<FellakteDbContext>("database");
        services.AddScoped<IPetRepository, PetRepository>();
        services.AddScoped<IVaccinationRepository, VaccinationRepository>();
        services.AddScoped<IMedicationRepository, MedicationRepository>();
        services.AddScoped<IMedicationIntakeRepository, MedicationIntakeRepository>();
        services.AddScoped<IReminderReader, ReminderReader>();

        return services;
    }

    public static async Task MigrateDatabaseAsync(this IServiceProvider services)
    {
        await using var scope = services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<FellakteDbContext>();
        await db.Database.MigrateAsync();
    }
}
