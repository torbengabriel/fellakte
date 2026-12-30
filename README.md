# Fellakte

A digital health record for your pets. "Fellakte" is German for "fur file".

> Work in progress: features are added step by step, see the roadmap below.

<p align="center">
  <img src="docs/screenshots/overview.png" width="23%" alt="List of pets">
  <img src="docs/screenshots/pet.png" width="23%" alt="Pet with medications and vaccinations">
  <img src="docs/screenshots/medication.png" width="23%" alt="Form for a medication">
  <img src="docs/screenshots/vaccination.png" width="23%" alt="Form for a vaccination">
</p>

## Tech stack

- **Backend:** .NET 10, ASP.NET Core Minimal APIs, Entity Framework Core
- **Database:** PostgreSQL 17
- **Tests:** xUnit
- **App:** Flutter, Riverpod
- **Tooling:** Docker Compose, Make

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

Run `make` to list all commands. No Make? `docker compose up --build` works too.

If port 3000, 8080 or 5432 is already in use, copy `.env.example` to `.env` and change
`WEB_PORT`, `API_PORT` or `DB_PORT`.

## Developing the app

With [Flutter](https://docs.flutter.dev/install) 3.50 or later, `make app` runs the app in Chrome with
hot reload.

For a phone or simulator, run `flutter run` in the `app` folder. A real phone cannot reach `localhost`,
so pass the address of your computer: `flutter run --dart-define=API_URL=http://192.168.0.10:8080`.

## API

| Method | Path             | Description   |
| ------ | ---------------- | ------------- |
| GET    | `/api/pets`      | List all pets |
| GET    | `/api/pets/{id}` | Get one pet   |
| POST   | `/api/pets`      | Create a pet  |
| PUT    | `/api/pets/{id}` | Update a pet  |
| DELETE | `/api/pets/{id}` | Delete a pet  |

The vaccination record and the medication plan of a pet work the same way under
`/api/pets/{petId}/vaccinations` and `/api/pets/{petId}/medications`.

Appointments at the vet work the same way under `/api/pets/{petId}/appointments`, and
`GET /api/appointments` lists those of all pets. `POST` pictures to `/{id}/photos`, up to 10 for each.

To set the photo of a pet, `PUT` a JPEG, PNG or WebP picture of up to 5 MB to `/api/pets/{id}/photo`.
It can then be loaded from `/api/pets/{id}/photo/{photoId}`.

`GET /api/reminders` returns what matters today, for all pets: the doses that are due, and
vaccinations that have expired or expire within 30 days. A booster replaces older vaccinations with
the same vaccine.

To mark a dose as given, `PUT` to `/api/pets/{petId}/medications/{id}/intakes/2026-06-15?time=08:00`.
`DELETE` undoes it. Leave out `time` if the plan has no times.

`GET /api/weather?latitude=50.94&longitude=6.96` returns the current weather, the next 24 hours, the
next days, and when it will rain or snow within the next 24 hours, for the next walk. The feature is optional: without this call, no
location leaves the app. Coordinates are rounded to about one kilometer.
`GET /api/weather/places?name=Köln` finds the coordinates of a place.

```sh
curl http://localhost:8080/api/pets \
  -H "Content-Type: application/json" \
  -d '{"name": "Peppy", "species": "dog", "breed": "Dackel", "dateOfBirth": "2021-05-14"}'
```

**Pets:** `name` and `species` are required. Species: `dog`, `cat`, `bird`, `reptile`, `horse`, `goat`,
`smallMammal`, `fish`, `exotic`, `other`.

**Vaccinations:** `vaccine` and `vaccinatedOn` are required, `validUntil`, `veterinarian` and
`batchNumber` are optional.

**Appointments:** `reason` and `date` are required, `time`, `veterinarian` and `notes` are optional.

**Medications:** everything is required except `times` and `endsOn`. For example, a quarter tablet
every four days at 8 am:

```json
{
  "name": "Example",
  "form": "tablet",
  "doseAmount": 0.25,
  "doseUnit": "piece",
  "intervalDays": 4,
  "times": ["08:00"],
  "startsOn": "2026-06-15"
}
```

- `form`: `tablet`, `capsule`, `drops`, `liquid`, `powder`, `paste`, `ointment`, `spray`, `spotOn`,
  `injection`, `other`
- `doseUnit`: `piece`, `drop`, `milliliter`, `milligram`, `gram`, `application`
- `intervalDays`: 1 is daily, 2 is every other day, and so on, counted from `startsOn`

Errors are returned as [problem details](https://www.rfc-editor.org/rfc/rfc9457).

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

## Tests

```sh
make test
```

Unit tests cover the rules of the domain. Integration tests call the real API with a real PostgreSQL
database (`fellakte_tests`), which is separate from your own data and recreated on every run.

`make app-test` checks and tests the app.

## Roadmap

- [x] Project skeleton: API, PostgreSQL, Docker Compose, Makefile
- [x] Manage pets
- [x] Store pets in PostgreSQL, automated tests
- [x] Vaccination record
- [x] Medication plan
- [x] Reminders: due vaccinations and today's medication
- [x] Weather for walks
- [x] App: manage pets
- [x] App: vaccination record and medication plan
- [x] App: reminders, mark doses as given
- [x] App: weather
- [x] Photos of pets
- [x] Appointments at the vet with notes and pictures
- [x] Themes for the weather

## Credits

Weather data by [Open-Meteo.com](https://open-meteo.com/) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)).
The free service is for non-commercial use.
Place names by [GeoNames](https://www.geonames.org/) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)).

The app uses the font [Inter](https://rsms.me/inter/) ([SIL Open Font License](app/assets/fonts/OFL.txt)).
