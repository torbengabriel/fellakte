using Fellakte.Application.Appointments;
using Fellakte.Application.Medications;
using Fellakte.Application.Pets;
using Fellakte.Application.Reminders;
using Fellakte.Application.Vaccinations;
using Fellakte.Application.Weather;
using Fellakte.Infrastructure.Appointments;
using Fellakte.Infrastructure.Medications;
using Fellakte.Infrastructure.Persistence;
using Fellakte.Infrastructure.Pets;
using Fellakte.Infrastructure.Reminders;
using Fellakte.Infrastructure.Vaccinations;
using Fellakte.Infrastructure.Weather;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Fellakte.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services) =>
        services.AddDatabase().AddWeather();

    private static IServiceCollection AddDatabase(this IServiceCollection services)
    {
        services.AddDbContext<FellakteDbContext>((provider, options) =>
        {
            var connectionString = provider.GetRequiredService<IConfiguration>().GetConnectionString("Default")
                ?? throw new InvalidOperationException("Connection string 'Default' is missing.");
            options.UseNpgsql(connectionString);
        });

        services.AddHealthChecks().AddDbContextCheck<FellakteDbContext>("database");
        services.AddScoped<IPetRepository, PetRepository>();
        services.AddScoped<IPetPhotoRepository, PetPhotoRepository>();
        services.AddScoped<IAppointmentRepository, AppointmentRepository>();
        services.AddScoped<IAppointmentPhotoRepository, AppointmentPhotoRepository>();
        services.AddScoped<IVaccinationRepository, VaccinationRepository>();
        services.AddScoped<IMedicationRepository, MedicationRepository>();
        services.AddScoped<IMedicationIntakeRepository, MedicationIntakeRepository>();
        services.AddScoped<IReminderReader, ReminderReader>();

        return services;
    }

    private static IServiceCollection AddWeather(this IServiceCollection services)
    {
        var timeout = TimeSpan.FromSeconds(5);

        services.AddHttpClient<IPlaceProvider, OpenMeteoPlaceProvider>(http =>
        {
            http.BaseAddress = new Uri("https://geocoding-api.open-meteo.com/");
            http.Timeout = timeout;
        });

        services.AddMemoryCache();
        services.AddHttpClient<OpenMeteoWeatherProvider>(http =>
        {
            http.BaseAddress = new Uri("https://api.open-meteo.com/");
            http.Timeout = timeout;
        });
        services.AddTransient<IWeatherProvider>(provider => new CachingWeatherProvider(
            provider.GetRequiredService<OpenMeteoWeatherProvider>(),
            provider.GetRequiredService<IMemoryCache>()));

        return services;
    }

    public static async Task MigrateDatabaseAsync(this IServiceProvider services)
    {
        await using var scope = services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<FellakteDbContext>();
        await db.Database.MigrateAsync();
    }
}
