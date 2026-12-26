FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /source

# Restore first so this layer stays cached until a project file changes.
COPY Directory.Build.props ./
COPY src/Fellakte.Api/Fellakte.Api.csproj src/Fellakte.Api/
COPY src/Fellakte.Application/Fellakte.Application.csproj src/Fellakte.Application/
COPY src/Fellakte.Domain/Fellakte.Domain.csproj src/Fellakte.Domain/
COPY src/Fellakte.Infrastructure/Fellakte.Infrastructure.csproj src/Fellakte.Infrastructure/
RUN dotnet restore src/Fellakte.Api/Fellakte.Api.csproj

COPY src/ src/
RUN dotnet publish src/Fellakte.Api/Fellakte.Api.csproj \
    --configuration Release --no-restore --output /app -p:UseAppHost=false

# Only built by "make test".
FROM build AS test
COPY global.json ./
COPY tests/ tests/
RUN dotnet build tests/Fellakte.UnitTests && dotnet build tests/Fellakte.IntegrationTests
ENTRYPOINT ["sh", "-c", "dotnet test --no-build --project tests/Fellakte.UnitTests && dotnet test --no-build --project tests/Fellakte.IntegrationTests"]

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "Fellakte.Api.dll"]
