# API

With `make up`, the API runs at <http://localhost:8080>.

To see all endpoints and try them out, open <http://localhost:8080/swagger>. The page is built from the
OpenAPI description at <http://localhost:8080/openapi/v1.json>, which is generated from the code. Both are
only available in development.

## Endpoints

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
`GET` and `DELETE` a single picture at `/{id}/photos/{photoId}`.

To set the photo of a pet, `PUT` a JPEG, PNG or WebP picture of up to 5 MB to `/api/pets/{id}/photo`.
It can then be loaded from `/api/pets/{id}/photo/{photoId}`. `DELETE /api/pets/{id}/photo` removes it.

`GET /api/reminders` returns what matters today, for all pets: the doses that are due, and
vaccinations that have expired or expire within 30 days. A booster replaces older vaccinations with
the same vaccine.

To mark a dose as given, `PUT` to `/api/pets/{petId}/medications/{id}/intakes/2026-06-15?time=08:00`.
`DELETE` undoes it. Leave out `time` if the plan has no times.

`GET /api/weather?latitude=50.94&longitude=6.96` returns the current weather, the next 24 hours, the
next days, and when it will rain or snow within the next 24 hours, for the next walk. The feature is
optional: without this call, no location leaves the app. Coordinates are rounded to about one
kilometer.
`GET /api/weather/places?name=Köln` finds the coordinates of a place.

`GET /health` tells whether the API is running.

```sh
curl http://localhost:8080/api/pets \
  -H "Content-Type: application/json" \
  -d '{"name": "Peppy", "species": "dog", "breed": "Dackel", "dateOfBirth": "2021-05-14"}'
```

## Fields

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
