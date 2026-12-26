import 'package:fellakte/app.dart';
import 'package:fellakte/core/calendar.dart';
import 'package:fellakte/features/pets/data/pet_repository.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/pets/model/species.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late FakePetRepository repository;

  setUp(() => repository = FakePetRepository());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          petRepositoryProvider.overrideWithValue(repository),
          todayProvider.overrideWithValue(() => DateTime(2026, 6, 15)),
        ],
        child: const FellakteApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('shows pets with breed or species and age', (tester) async {
    repository.pets = [
      Pet(
        id: '1',
        details: PetDetails(
          name: 'Peppy',
          species: Species.dog,
          breed: 'Dackel',
          dateOfBirth: DateTime(2021, 5, 14),
        ),
      ),
      Pet(
        id: '2',
        details: PetDetails(
          name: 'Klara',
          species: Species.cat,
          dateOfBirth: DateTime(2026, 5, 10),
        ),
      ),
      const Pet(
        id: '3',
        details: PetDetails(name: 'Rio', species: Species.bird),
      ),
    ];

    await pumpApp(tester);

    expect(find.text('Dackel · 5 Jahre'), findsOneWidget);
    expect(find.text('Katze · 1 Monat'), findsOneWidget);
    expect(find.text('Vogel'), findsOneWidget);
  });

  testWidgets('adds a pet', (tester) async {
    await pumpApp(tester);
    expect(find.text('Noch keine Tiere'), findsOneWidget);

    await tester.tap(find.text('Tier hinzufügen'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Name'), ' Peppy ');
    await tester.tap(find.text('Hund'));
    await tester.enterText(field('Chipnummer'), '276 0981 0123 4567');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Meine Tiere'), findsOneWidget);
    expect(find.text('Peppy'), findsOneWidget);
    expect(repository.pets.single.details.chipNumber, '276098101234567');
  });

  testWidgets('explains what is missing', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Tier hinzufügen'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Chipnummer'), '123');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte gib einen Namen ein.'), findsOneWidget);
    expect(find.text('Bitte wähl eine Tierart.'), findsOneWidget);
    expect(find.text('Die Chipnummer hat 15 Ziffern.'), findsOneWidget);
    expect(repository.pets, isEmpty);

    await tester.enterText(field('Name'), 'Peppy');
    await tester.pumpAndSettle();
    expect(find.text('Bitte gib einen Namen ein.'), findsNothing);
  });

  testWidgets('edits a pet and keeps the other details', (tester) async {
    repository.pets = [
      Pet(
        id: '1',
        details: PetDetails(
          name: 'Pepy',
          species: Species.dog,
          breed: 'Dackel',
          dateOfBirth: DateTime(2021, 5, 14),
        ),
      ),
    ];
    await pumpApp(tester);

    await tester.tap(find.text('Pepy'));
    await tester.pumpAndSettle();
    expect(find.text('14. Mai 2021'), findsOneWidget);
    await tester.enterText(field('Name'), 'Peppy');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Peppy'), findsOneWidget);
    expect(find.text('Dackel · 5 Jahre'), findsOneWidget);
  });

  testWidgets('deletes a pet only after confirmation', (tester) async {
    repository.pets = [
      const Pet(
        id: '1',
        details: PetDetails(name: 'Peppy', species: Species.dog),
      ),
    ];
    await pumpApp(tester);
    await tester.tap(find.text('Peppy'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(repository.pets, hasLength(1));

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(repository.pets, isEmpty);
    expect(find.text('Noch keine Tiere'), findsOneWidget);
  });

  testWidgets('keeps the input if saving fails', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Tier hinzufügen'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Name'), 'Peppy');
    await tester.tap(find.text('Hund'));

    repository.isOffline = true;
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Speichern hat nicht geklappt'), findsOneWidget);
    expect(find.text('Peppy'), findsOneWidget);
  });

  testWidgets('can be retried if loading fails', (tester) async {
    repository.isOffline = true;
    await pumpApp(tester);
    expect(find.text('Keine Verbindung zum Server'), findsOneWidget);

    repository.isOffline = false;
    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Tiere'), findsOneWidget);
  });
}

class FakePetRepository implements PetRepository {
  List<Pet> pets = [];
  bool isOffline = false;

  @override
  Future<List<Pet>> list() async {
    _checkConnection();
    return [...pets];
  }

  @override
  Future<void> create(PetDetails details) async {
    _checkConnection();
    pets.add(Pet(id: 'new', details: details));
  }

  @override
  Future<void> update(String id, PetDetails details) async {
    _checkConnection();
    pets = [
      for (final pet in pets)
        pet.id == id ? Pet(id: id, details: details) : pet,
    ];
  }

  @override
  Future<void> delete(String id) async {
    _checkConnection();
    pets.removeWhere((pet) => pet.id == id);
  }

  void _checkConnection() {
    if (isOffline) {
      throw Exception('offline');
    }
  }
}
