import 'dart:typed_data';

import 'package:fellakte/app.dart';
import 'package:fellakte/core/calendar.dart';
import 'package:fellakte/features/appointments/data/appointment_repository.dart';
import 'package:fellakte/features/appointments/model/appointment.dart';
import 'package:fellakte/features/medications/data/medication_repository.dart';
import 'package:fellakte/features/medications/model/medication.dart';
import 'package:fellakte/features/pets/data/pet_repository.dart';
import 'package:fellakte/features/pets/data/photo_picker.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/reminders/data/reminder_repository.dart';
import 'package:fellakte/features/reminders/model/daily_reminders.dart';
import 'package:fellakte/features/vaccinations/data/vaccination_repository.dart';
import 'package:fellakte/features/vaccinations/model/vaccination.dart';
import 'package:fellakte/features/weather/data/weather_repository.dart';
import 'package:fellakte/features/weather/data/weather_settings_store.dart';
import 'package:fellakte/features/weather/model/place.dart';
import 'package:fellakte/features/weather/model/weather.dart';
import 'package:fellakte/features/weather/model/weather_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The app with everything kept in memory. It is June 15, 2026, 12:20.
class TestApp {
  final pets = FakePetRepository();
  final photoPicker = FakePhotoPicker();
  final vaccinations = FakeVaccinationRepository();
  final medications = FakeMedicationRepository();
  final reminders = FakeReminderRepository();
  final appointments = FakeAppointmentRepository();
  final weather = FakeWeatherRepository();
  final weatherSettings = FakeWeatherSettingsStore();

  Future<void> pump(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          petRepositoryProvider.overrideWithValue(pets),
          photoPickerProvider.overrideWithValue(photoPicker),
          vaccinationRepositoryProvider.overrideWithValue(vaccinations),
          medicationRepositoryProvider.overrideWithValue(medications),
          reminderRepositoryProvider.overrideWithValue(reminders),
          appointmentRepositoryProvider.overrideWithValue(appointments),
          weatherRepositoryProvider.overrideWithValue(weather),
          weatherSettingsStoreProvider.overrideWithValue(weatherSettings),
          nowProvider.overrideWithValue(() => DateTime(2026, 6, 15, 12, 20)),
          todayProvider.overrideWithValue(() => DateTime(2026, 6, 15)),
        ],
        child: const FellakteApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

mixin _Connection {
  bool isOffline = false;

  void checkConnection() {
    if (isOffline) {
      throw Exception('offline');
    }
  }
}

class FakePetRepository with _Connection implements PetRepository {
  List<Pet> pets = [];

  @override
  Future<List<Pet>> list() async {
    checkConnection();
    return [...pets];
  }

  @override
  Future<void> create(PetDetails details) async {
    checkConnection();
    pets.add(Pet(id: 'new', details: details));
  }

  @override
  Future<void> update(String id, PetDetails details) async {
    checkConnection();
    pets = [
      for (final pet in pets)
        pet.id == id
            ? Pet(id: id, details: details, photoId: pet.photoId)
            : pet,
    ];
  }

  @override
  Future<void> delete(String id) async {
    checkConnection();
    pets.removeWhere((pet) => pet.id == id);
  }

  @override
  Uri? photoUrl(Pet pet) =>
      pet.photoId == null ? null : Uri.parse('http://test/${pet.photoId}');

  @override
  Future<void> changePhoto(String id, Uint8List photo) async =>
      _setPhotoId(id, 'photo-${photo.length}');

  @override
  Future<void> removePhoto(String id) async => _setPhotoId(id, null);

  void _setPhotoId(String id, String? photoId) {
    checkConnection();
    pets = [
      for (final pet in pets)
        pet.id == id
            ? Pet(id: id, details: pet.details, photoId: photoId)
            : pet,
    ];
  }
}

class FakeVaccinationRepository
    with _Connection
    implements VaccinationRepository {
  List<Vaccination> vaccinations = [];

  @override
  Future<List<Vaccination>> list(String petId) async {
    checkConnection();
    return [...vaccinations];
  }

  @override
  Future<void> create(String petId, VaccinationDetails details) async {
    checkConnection();
    vaccinations.add(Vaccination(id: 'new', details: details));
  }

  @override
  Future<void> update(
    String petId,
    String id,
    VaccinationDetails details,
  ) async {
    checkConnection();
    vaccinations = [
      for (final item in vaccinations)
        item.id == id ? Vaccination(id: id, details: details) : item,
    ];
  }

  @override
  Future<void> delete(String petId, String id) async {
    checkConnection();
    vaccinations.removeWhere((item) => item.id == id);
  }
}

class FakeMedicationRepository
    with _Connection
    implements MedicationRepository {
  List<Medication> medications = [];

  @override
  Future<List<Medication>> list(String petId) async {
    checkConnection();
    return [...medications];
  }

  @override
  Future<void> create(String petId, MedicationDetails details) async {
    checkConnection();
    medications.add(Medication(id: 'new', details: details));
  }

  @override
  Future<void> update(
    String petId,
    String id,
    MedicationDetails details,
  ) async {
    checkConnection();
    medications = [
      for (final item in medications)
        item.id == id ? Medication(id: id, details: details) : item,
    ];
  }

  @override
  Future<void> delete(String petId, String id) async {
    checkConnection();
    medications.removeWhere((item) => item.id == id);
  }
}

class FakeReminderRepository with _Connection implements ReminderRepository {
  List<DoseReminder> doses = [];
  List<VaccinationReminder> vaccinations = [];

  @override
  Future<DailyReminders> today() async {
    checkConnection();
    return DailyReminders(
      date: DateTime(2026, 6, 15),
      doses: [...doses],
      vaccinations: [...vaccinations],
    );
  }

  @override
  Future<void> markAsGiven(DoseReminder dose, DateTime date) =>
      _setGivenAt(dose, DateTime(2026, 6, 15, 8, 3));

  @override
  Future<void> markAsOpen(DoseReminder dose, DateTime date) =>
      _setGivenAt(dose, null);

  Future<void> _setGivenAt(DoseReminder dose, DateTime? givenAt) async {
    checkConnection();
    doses = [
      for (final item in doses)
        item.medicationId == dose.medicationId && item.time == dose.time
            ? DoseReminder(
                petId: item.petId,
                petName: item.petName,
                medicationId: item.medicationId,
                name: item.name,
                form: item.form,
                doseAmount: item.doseAmount,
                doseUnit: item.doseUnit,
                time: item.time,
                givenAt: givenAt,
              )
            : item,
    ];
  }
}

class FakeWeatherRepository with _Connection implements WeatherRepository {
  static const cologne = Place(
    name: 'Köln',
    region: 'Nordrhein-Westfalen',
    country: 'Deutschland',
    latitude: 50.93,
    longitude: 6.95,
  );

  Weather weather = const Weather(
    temperature: 14.3,
    apparentTemperature: 12.8,
    windSpeed: 21.4,
    windDirection: 225,
    condition: WeatherCondition.cloudy,
    isDay: true,
  );

  /// The places the weather was loaded for.
  final requests = <Place>[];

  @override
  Future<Weather> weatherAt(Place place) async {
    requests.add(place);
    checkConnection();
    return weather;
  }

  @override
  Future<List<Place>> searchPlaces(String name) async {
    checkConnection();
    return [if (name == 'Köln') cologne];
  }
}

class FakeWeatherSettingsStore implements WeatherSettingsStore {
  WeatherSettings settings = const WeatherSettings();

  @override
  Future<WeatherSettings> load() async => settings;

  @override
  Future<void> save(WeatherSettings settings) async => this.settings = settings;
}

class FakePhotoPicker implements PhotoPicker {
  /// The next picture. Null stands for a user who cancels.
  Uint8List? photo;
  PhotoSource? lastSource;

  @override
  Future<Uint8List?> pick(PhotoSource source, {required double maxSize}) async {
    lastSource = source;
    return photo;
  }
}

class FakeAppointmentRepository
    with _Connection
    implements AppointmentRepository {
  List<Appointment> appointments = [];

  /// Lets only the upload of photos fail.
  bool photosFail = false;

  int _photos = 0;

  @override
  Future<List<Appointment>> list() async {
    checkConnection();
    return [...appointments]
      ..sort((a, b) => a.details.date.compareTo(b.details.date));
  }

  @override
  Future<Appointment> create(String petId, AppointmentDetails details) async {
    checkConnection();
    final appointment = Appointment(
      id: 'new-${appointments.length}',
      petId: petId,
      details: details,
    );
    appointments.add(appointment);
    return appointment;
  }

  @override
  Future<void> update(Appointment appointment, AppointmentDetails details) =>
      _replace(appointment, details: details);

  @override
  Future<void> delete(Appointment appointment) async {
    checkConnection();
    appointments.removeWhere((item) => item.id == appointment.id);
  }

  @override
  Uri photoUrl(Appointment appointment, String photoId) =>
      Uri.parse('http://test/$photoId');

  @override
  Future<String> addPhoto(Appointment appointment, Uint8List photo) async {
    if (photosFail) {
      throw Exception('upload failed');
    }
    final id = 'photo-${_photos++}';
    await _replace(appointment, addPhotoId: id);
    return id;
  }

  @override
  Future<void> deletePhoto(Appointment appointment, String photoId) =>
      _replace(appointment, removePhotoId: photoId);

  Future<void> _replace(
    Appointment appointment, {
    AppointmentDetails? details,
    String? addPhotoId,
    String? removePhotoId,
  }) async {
    checkConnection();
    appointments = [
      for (final item in appointments)
        item.id == appointment.id
            ? Appointment(
                id: item.id,
                petId: item.petId,
                details: details ?? item.details,
                photoIds: [
                  for (final id in item.photoIds)
                    if (id != removePhotoId) id,
                  ?addPhotoId,
                ],
              )
            : item,
    ];
  }
}
