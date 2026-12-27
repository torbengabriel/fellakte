import 'package:fellakte/features/medications/model/dosage.dart';
import 'package:fellakte/features/medications/model/medication.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/pets/model/species.dart';
import 'package:fellakte/features/vaccinations/model/vaccination.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

void main() {
  late TestApp app;

  setUp(() {
    app = TestApp();
    app.pets.pets = [
      const Pet(
        id: '1',
        details: PetDetails(name: 'Peppy', species: Species.dog),
      ),
    ];
  });

  Future<void> openPet(WidgetTester tester) async {
    await app.pump(tester);
    await tester.tap(find.text('Peppy'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('adds a quarter tablet every four days', (tester) async {
    await openPet(tester);
    await tap(tester, find.byTooltip('Medikament hinzufügen'));

    await tester.enterText(field('Name des Medikaments'), 'Beispielmittel');
    await tester.enterText(field('Menge'), '1/4');
    await tap(tester, find.text('Anderer Abstand'));
    await tester.enterText(field('Alle wie viele Tage?'), '4');
    await tap(tester, find.text('Uhrzeit'));
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('Speichern'));

    expect(find.text('1/4 Tablette'), findsOneWidget);
    expect(find.text('Alle 4 Tage · 08:00 Uhr'), findsOneWidget);
    expect(find.text('Heute dran'), findsOneWidget);
    expect(app.medications.medications.single.details.toJson(), {
      'name': 'Beispielmittel',
      'form': 'tablet',
      'doseAmount': 0.25,
      'doseUnit': 'piece',
      'intervalDays': 4,
      'times': ['08:00'],
      'startsOn': '2026-06-15',
      'endsOn': null,
    });
  });

  testWidgets('choosing a form suggests its usual unit', (tester) async {
    await openPet(tester);
    await tap(tester, find.byTooltip('Medikament hinzufügen'));

    await tester.enterText(field('Name des Medikaments'), 'Augentropfen');
    await tap(tester, find.text('Tablette'));
    await tap(tester, find.text('Tropfen').last);
    await tester.enterText(field('Menge'), '2');
    await tap(tester, find.text('Speichern'));

    expect(find.text('2 Tropfen'), findsOneWidget);
  });

  testWidgets('explains what is missing in a medication', (tester) async {
    await openPet(tester);
    await tap(tester, find.byTooltip('Medikament hinzufügen'));
    await tap(tester, find.text('Anderer Abstand'));
    await tap(tester, find.text('Speichern'));

    expect(find.text('Bitte gib einen Namen ein.'), findsOneWidget);
    expect(
      find.text('Bitte gib eine Menge wie 1/4, 2 oder 0,5 ein.'),
      findsOneWidget,
    );
    expect(find.text('Bitte gib eine Zahl von 1 bis 365 ein.'), findsOneWidget);
    expect(app.medications.medications, isEmpty);
  });

  testWidgets('editing a medication keeps what is not touched', (tester) async {
    final details = MedicationDetails(
      name: 'Beispielmittel',
      form: DosageForm.tablet,
      doseAmount: 0.333,
      doseUnit: DoseUnit.piece,
      intervalDays: 10,
      times: const ['08:00', '20:30'],
      startsOn: DateTime(2026, 6, 10),
      endsOn: DateTime(2026, 7, 10),
    );
    app.medications.medications = [Medication(id: '1', details: details)];
    await openPet(tester);
    expect(find.text('Nächstes Mal: Sa., 20. Juni'), findsOneWidget);

    await tap(tester, find.text('Beispielmittel'));
    await tap(tester, find.text('Speichern'));

    expect(
      app.medications.medications.single.details.toJson(),
      details.toJson(),
    );
  });

  testWidgets('adds a vaccination given today', (tester) async {
    await openPet(tester);
    await tap(tester, find.byTooltip('Impfung hinzufügen'));
    await tester.enterText(field('Impfung gegen'), 'Tollwut');
    await tester.enterText(field('Tierarztpraxis'), 'Dr. Sommer');
    await tap(tester, find.text('Speichern'));

    expect(find.text('Tollwut'), findsOneWidget);
    expect(find.text('Geimpft am 15.6.2026 · Dr. Sommer'), findsOneWidget);
  });

  testWidgets('warns of an expired vaccination and deletes it', (tester) async {
    app.vaccinations.vaccinations = [
      Vaccination(
        id: '1',
        details: VaccinationDetails(
          vaccine: 'Tollwut',
          vaccinatedOn: DateTime(2023, 6, 1),
          validUntil: DateTime(2026, 6, 1),
        ),
      ),
    ];
    await openPet(tester);
    expect(find.text('Abgelaufen am 1.6.2026'), findsOneWidget);

    await tap(tester, find.text('Tollwut'));
    await tap(tester, find.byTooltip('Löschen'));
    expect(find.text('Tollwut löschen?'), findsOneWidget);
    await tap(tester, find.text('Löschen'));

    expect(find.text('Noch keine Impfungen eingetragen.'), findsOneWidget);
  });

  testWidgets('one section can fail while the other works', (tester) async {
    app.vaccinations.isOffline = true;
    await openPet(tester);

    expect(find.text('Keine Medikamente eingetragen.'), findsOneWidget);
    expect(find.text('Keine Verbindung zum Server'), findsOneWidget);

    app.vaccinations.isOffline = false;
    await tap(tester, find.text('Erneut versuchen'));
    expect(find.text('Noch keine Impfungen eingetragen.'), findsOneWidget);
  });
}
