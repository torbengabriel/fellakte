using System.Text.Json;
using System.Text.Json.Serialization;
using Fellakte.Api.ErrorHandling;
using Fellakte.Api.Json;
using Fellakte.Api.Medications;
using Fellakte.Api.Pets;
using Fellakte.Api.Reminders;
using Fellakte.Api.Time;
using Fellakte.Api.Vaccinations;
using Fellakte.Api.Weather;
using Fellakte.Application.Medications;
using Fellakte.Application.Pets;
using Fellakte.Application.Reminders;
using Fellakte.Application.Vaccinations;
using Fellakte.Application.Weather;
using Fellakte.Infrastructure;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ValidationExceptionHandler>();
builder.Services.AddExceptionHandler<WeatherUnavailableExceptionHandler>();

builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.Converters.Add(
        new JsonStringEnumConverter(JsonNamingPolicy.CamelCase, allowIntegerValues: false));
    options.SerializerOptions.Converters.Add(new HourMinuteConverter());
});

// Answer malformed requests with 400 in every environment instead of throwing in Development.
builder.Services.Configure<RouteHandlerOptions>(options => options.ThrowOnBadRequest = false);

var timeZone = TimeZoneInfo.FindSystemTimeZoneById(builder.Configuration["TimeZone"] ?? "Europe/Berlin");
builder.Services.AddSingleton<TimeProvider>(new ZonedTimeProvider(timeZone));
builder.Services.AddScoped<IPetService, PetService>();
builder.Services.AddScoped<IVaccinationService, VaccinationService>();
builder.Services.AddScoped<IMedicationService, MedicationService>();
builder.Services.AddScoped<IMedicationIntakeService, MedicationIntakeService>();
builder.Services.AddScoped<IReminderService, ReminderService>();
builder.Services.AddScoped<IWeatherService, WeatherService>();
builder.Services.AddInfrastructure();

var app = builder.Build();

app.UseExceptionHandler();
app.UseStatusCodePages();

app.MapHealthChecks("/health");
app.MapPetEndpoints();
app.MapVaccinationEndpoints();
app.MapMedicationEndpoints();
app.MapMedicationIntakeEndpoints();
app.MapReminderEndpoints();
app.MapWeatherEndpoints();

await app.Services.MigrateDatabaseAsync();

await app.RunAsync();
