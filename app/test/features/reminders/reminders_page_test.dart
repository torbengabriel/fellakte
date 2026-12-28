import 'package:fellakte/features/medications/model/dosage.dart';
import 'package:fellakte/features/medications/model/medication.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/pets/model/species.dart';
import 'package:fellakte/features/reminders/model/daily_reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

void main() {
  late TestApp app;

  DoseReminder dose(String time) => DoseReminder(
    petId: '1',
    petName: 'Peppy',
    medicationId: 'm',
    name: 'Beispielmittel',
    form: DosageForm.tablet,
    doseAmount: 0.25,
    doseUnit: DoseUnit.piece,
    time: time,
  );

  setUp(() {
    app = TestApp();
    app.pets.pets = [
      const Pet(
        id: '1',
        details: PetDetails(name: 'Peppy', species: Species.dog),
      ),
    ];
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder badge(String text) =>
      find.descendant(of: find.byType(Badge), matching: find.text(text));

  final medicationsTab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text('Medikamente'),
  );

  testWidgets('marks a dose as given and takes it back', (tester) async {
    app.reminders.doses = [dose('08:00'), dose('20:00')];
    await app.pump(tester);
    expect(badge('2'), findsOneWidget);

    await tap(tester, medicationsTab);
    expect(find.text('Montag, 15. Juni'), findsOneWidget);
    expect(find.text('Peppy · 1/4 Tablette'), findsNWidgets(2));

    await tap(tester, find.text('08:00'));
    expect(find.text('Gegeben um 08:03 Uhr'), findsOneWidget);
    expect(badge('1'), findsOneWidget);

    await tap(tester, find.text('20:00'));
    expect(find.text('Für heute ist alles gegeben.'), findsOneWidget);
    expect(badge('0'), findsNothing);

    await tap(tester, find.text('08:00'));
    expect(find.text('Gegeben um 08:03 Uhr'), findsOneWidget);
    expect(badge('1'), findsOneWidget);
  });

  testWidgets('a dose stays open if saving fails', (tester) async {
    app.reminders.doses = [dose('08:00')];
    await app.pump(tester);
    await tap(tester, medicationsTab);

    app.reminders.isOffline = true;
    await tap(tester, find.text('08:00'));

    expect(find.textContaining('Speichern hat nicht geklappt'), findsOneWidget);
    expect(find.textContaining('Gegeben um'), findsNothing);
    expect(badge('1'), findsOneWidget);
  });

  testWidgets('says that nothing is due', (tester) async {
    await app.pump(tester);
    await tap(tester, medicationsTab);

    expect(find.text('Heute stehen keine Medikamente an.'), findsOneWidget);
    expect(find.text('Impfungen'), findsNothing);
  });

  testWidgets('leads from a vaccination to the pet', (tester) async {
    app.reminders.vaccinations = [
      VaccinationReminder(
        petId: '1',
        petName: 'Peppy',
        vaccine: 'Tollwut',
        validUntil: DateTime(2026, 6, 1),
        isExpired: true,
      ),
    ];
    await app.pump(tester);
    await tap(tester, medicationsTab);
    expect(find.text('Abgelaufen am 1.6.2026'), findsOneWidget);

    await tap(tester, find.text('Tollwut'));

    expect(find.text('Impfpass'), findsOneWidget);
  });

  testWidgets('is up to date when the app is opened again', (tester) async {
    await app.pump(tester);
    app.reminders.doses = [dose('08:00')];

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(badge('1'), findsOneWidget);
  });

  testWidgets('the pet page shows whether the dose was given', (tester) async {
    app.medications.medications = [
      Medication(
        id: 'm',
        details: MedicationDetails(
          name: 'Beispielmittel',
          form: DosageForm.tablet,
          doseAmount: 0.25,
          doseUnit: DoseUnit.piece,
          intervalDays: 4,
          times: const ['08:00'],
          startsOn: DateTime(2026, 6, 15),
        ),
      ),
    ];
    app.reminders.doses = [dose('08:00')];
    await app.pump(tester);

    await tap(tester, find.text('Peppy'));
    expect(find.text('Heute dran'), findsOneWidget);
    await tap(tester, find.byType(BackButton));

    await tap(tester, medicationsTab);
    await tap(tester, find.text('08:00'));
    await tap(tester, find.text('Tiere'));
    await tap(tester, find.text('Peppy').hitTestable());

    expect(find.text('Heute schon gegeben'), findsOneWidget);
    expect(find.text('Heute dran'), findsNothing);
  });
}
