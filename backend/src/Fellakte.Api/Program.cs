using System.Text.Json;
using System.Text.Json.Serialization;
using Fellakte.Api.ErrorHandling;
using Fellakte.Api.Pets;
using Fellakte.Application.Pets;
using Fellakte.Infrastructure.Pets;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ValidationExceptionHandler>();
builder.Services.AddHealthChecks();

builder.Services.ConfigureHttpJsonOptions(options =>
    options.SerializerOptions.Converters.Add(
        new JsonStringEnumConverter(JsonNamingPolicy.CamelCase, allowIntegerValues: false)));

// Answer malformed requests with 400 in every environment instead of throwing in Development.
builder.Services.Configure<RouteHandlerOptions>(options => options.ThrowOnBadRequest = false);

builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddSingleton<IPetRepository, InMemoryPetRepository>();
builder.Services.AddScoped<IPetService, PetService>();

var app = builder.Build();

app.UseExceptionHandler();
app.UseStatusCodePages();

app.MapHealthChecks("/health");
app.MapPetEndpoints();

app.Run();
