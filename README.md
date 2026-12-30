# Fellakte

A digital health record for your pets. "Fellakte" is German for "fur file".

<p align="center">
  <img src="docs/screenshots/demo.gif" width="300" alt="A tour of the app: pets, medication, appointments and weather">
</p>

<p align="center">
  <img src="docs/screenshots/overview.png" width="23%" alt="List of pets with the weather above">
  <img src="docs/screenshots/pet.png" width="23%" alt="Pet with medications and vaccinations">
  <img src="docs/screenshots/medication.png" width="23%" alt="Form for a medication">
  <img src="docs/screenshots/vaccination.png" width="23%" alt="Form for a vaccination">
</p>

## Features

- **Pets:** all your animals in one place, with photos
- **Medication plan:** from "twice a day" to "a quarter tablet every four days"
- **Vaccination record:** shows what has expired or is due soon
- **Reminders:** what matters today, with doses to check off
- **Appointments:** visits to the vet with notes and pictures
- **Weather:** says when it will rain before the next walk, in six designs. It is optional and off by
  default.

The app is in German. It runs in the browser and can be added to the home screen of a phone.

## Getting started

You need Docker with Compose v2, and Make.

```sh
make up
```

This starts the database, the API and the app. The first start takes a few minutes. Then open
<http://localhost:3000>.

`make up` also prints an address for your phone. Open it in the same Wi-Fi, and use "Add to Home
Screen" to keep it next to your other apps. There is no login yet, so only do this in a network you
trust.

No Make? `docker compose up --build` works too.

If port 3000, 8080 or 5432 is already in use, copy `.env.example` to `.env` and change
`WEB_PORT`, `API_PORT` or `DB_PORT`.

## Tech stack

- **Backend:** .NET 10, ASP.NET Core Minimal APIs, Entity Framework Core
- **Database:** PostgreSQL 17
- **Tests:** xUnit
- **App:** Flutter, Riverpod
- **Tooling:** Docker Compose, Make

## Architecture

```
Api ──────────────► Application ──► Domain
 └► Infrastructure ──────▲
```

- **Domain:** entities and their rules, no dependencies
- **Application:** use cases, and the interfaces they need (e.g. `IPetRepository`)
- **Infrastructure:** implementations of those interfaces
- **Api:** HTTP endpoints and dependency injection

Database migrations are applied when the API starts. "Today" is the day in the time zone set by
`TimeZone` in `appsettings.json` (default: `Europe/Berlin`).

The endpoints are described in [docs/api.md](docs/api.md).

## Development

Run `make` to list all commands.

With [Flutter](https://docs.flutter.dev/install) 3.50 or later, `make app` runs the app in Chrome with
hot reload.

For a phone or simulator, run `flutter run` in the `app` folder. A real phone cannot reach `localhost`,
so pass the address of your computer: `flutter run --dart-define=API_URL=http://192.168.0.10:8080`.

### Tests

```sh
make test
```

Unit tests cover the rules of the domain. Integration tests call the real API with a real PostgreSQL
database (`fellakte_tests`), which is separate from your own data and recreated on every run.

`make app-test` checks and tests the app.

## Credits

Weather data by [Open-Meteo.com](https://open-meteo.com/) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)).
The free service is for non-commercial use.
Place names by [GeoNames](https://www.geonames.org/) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)).

The app uses the font [Inter](https://rsms.me/inter/) ([SIL Open Font License](app/assets/fonts/OFL.txt)).
