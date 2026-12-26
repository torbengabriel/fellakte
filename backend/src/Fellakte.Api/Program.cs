using System.Text.Json;
using System.Text.Json.Serialization;
using Fellakte.Api.ErrorHandling;
using Fellakte.Api.Pets;
using Fellakte.Api.Vaccinations;
using Fellakte.Application.Pets;
using Fellakte.Application.Vaccinations;
using Fellakte.Infrastructure;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ValidationExceptionHandler>();

builder.Services.ConfigureHttpJsonOptions(options =>
    options.SerializerOptions.Converters.Add(
        new JsonStringEnumConverter(JsonNamingPolicy.CamelCase, allowIntegerValues: false)));

// Answer malformed requests with 400 in every environment instead of throwing in Development.
builder.Services.Configure<RouteHandlerOptions>(options => options.ThrowOnBadRequest = false);

builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddScoped<IPetService, PetService>();
builder.Services.AddScoped<IVaccinationService, VaccinationService>();
builder.Services.AddInfrastructure();

var app = builder.Build();

app.UseExceptionHandler();
app.UseStatusCodePages();

app.MapHealthChecks("/health");
app.MapPetEndpoints();
app.MapVaccinationEndpoints();

await app.Services.MigrateDatabaseAsync();

await app.RunAsync();
