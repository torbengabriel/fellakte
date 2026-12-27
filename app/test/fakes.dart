import 'package:fellakte/app.dart';
import 'package:fellakte/core/calendar.dart';
import 'package:fellakte/features/medications/data/medication_repository.dart';
import 'package:fellakte/features/medications/model/medication.dart';
import 'package:fellakte/features/pets/data/pet_repository.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/vaccinations/data/vaccination_repository.dart';
import 'package:fellakte/features/vaccinations/model/vaccination.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The app with everything kept in memory. Today is June 15, 2026.
class TestApp {
  final pets = FakePetRepository();
  final vaccinations = FakeVaccinationRepository();
  final medications = FakeMedicationRepository();

  Future<void> pump(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          petRepositoryProvider.overrideWithValue(pets),
          vaccinationRepositoryProvider.overrideWithValue(vaccinations),
          medicationRepositoryProvider.overrideWithValue(medications),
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
        pet.id == id ? Pet(id: id, details: details) : pet,
    ];
  }

  @override
  Future<void> delete(String id) async {
    checkConnection();
    pets.removeWhere((pet) => pet.id == id);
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
