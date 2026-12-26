using Fellakte.Infrastructure.Persistence;
using Fellakte.IntegrationTests.Weather;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

// One API and one database for all test classes, because they run in parallel.
[assembly: AssemblyFixture(typeof(Fellakte.IntegrationTests.ApiFactory))]

namespace Fellakte.IntegrationTests;

/// <summary>Runs the real API against a fresh PostgreSQL database that only the tests use.</summary>
public sealed class ApiFactory : WebApplicationFactory<Program>, IAsyncLifetime
{
    private static readonly string ConnectionString =
        Environment.GetEnvironmentVariable("TEST_DATABASE")
        ?? "Host=localhost;Database=fellakte_tests;Username=fellakte;Password=fellakte";

    public OpenMeteoStub OpenMeteo { get; } = new();

    public async ValueTask InitializeAsync()
    {
        // The API creates the database again when it applies its migrations on startup.
        var options = new DbContextOptionsBuilder<FellakteDbContext>().UseNpgsql(ConnectionString).Options;
        await using var db = new FellakteDbContext(options);
        await db.Database.EnsureDeletedAsync();

        // Start once up front. Otherwise parallel test classes could each start the API.
        StartServer();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseSetting("ConnectionStrings:Default", ConnectionString);
        builder.ConfigureTestServices(services =>
        {
            services.AddSingleton<TimeProvider, FixedClock>();
            services.ConfigureHttpClientDefaults(http => http.ConfigurePrimaryHttpMessageHandler(() => OpenMeteo));
        });
    }
}
