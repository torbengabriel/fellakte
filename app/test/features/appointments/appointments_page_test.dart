import 'dart:typed_data';

import 'package:fellakte/features/appointments/model/appointment.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/pets/model/species.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

void main() {
  late TestApp app;

  Pet pet(String id, String name) => Pet(
    id: id,
    details: PetDetails(name: name, species: Species.dog),
  );

  Appointment appointment(
    String reason,
    DateTime date, {
    String petId = '1',
    String? time,
    List<String> photoIds = const [],
  }) => Appointment(
    id: reason,
    petId: petId,
    details: AppointmentDetails(reason: reason, date: date, time: time),
    photoIds: photoIds,
  );

  setUp(() {
    app = TestApp();
    app.pets.pets = [pet('1', 'Peppy')];
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openPage(WidgetTester tester) async {
    await app.pump(tester);
    await tap(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Termine'),
      ),
    );
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder day(String label) => find.bySemanticsLabel(label);

  testWidgets('lists what is next, then the past', (tester) async {
    app.pets.pets = [pet('1', 'Peppy'), pet('2', 'Klara')];
    app.appointments.appointments = [
      appointment('Zähne', DateTime(2026, 5, 4)),
      appointment('Blutbild', DateTime(2026, 6, 1), petId: '2'),
      appointment('Kontrolle', DateTime(2026, 6, 20), time: '10:30'),
      appointment('Impfung', DateTime(2026, 6, 15), petId: '2'),
    ];
    await openPage(tester);

    final order = [
      'Bevorstehend',
      'Klara · Impfung',
      'Peppy · Kontrolle',
      'Vergangen',
      'Klara · Blutbild',
      'Peppy · Zähne',
    ].map((text) => tester.getTopLeft(find.text(text)).dy).toList();
    expect(order, [...order]..sort());
    expect(find.text('Sa., 20. Juni 2026 · 10:30 Uhr'), findsOneWidget);
  });

  testWidgets('shows one day and suggests it for a new one', (tester) async {
    app.appointments.appointments = [
      appointment('Kontrolle', DateTime(2026, 6, 20)),
      appointment('Impfung', DateTime(2026, 6, 25)),
    ];
    await openPage(tester);

    await tap(tester, day('20. Juni 2026, mit Termin'));
    expect(find.text('Peppy · Kontrolle'), findsOneWidget);
    expect(find.text('Peppy · Impfung'), findsNothing);

    await tap(tester, day('22. Juni 2026'));
    expect(find.text('Keine Termine an diesem Tag.'), findsOneWidget);

    await tap(tester, find.byTooltip('Termin hinzufügen'));
    expect(find.text('22. Juni 2026'), findsOneWidget);
    await tester.enterText(field('Grund'), 'Krallen');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Peppy · Krallen'), findsOneWidget);

    await tap(tester, day('22. Juni 2026, mit Termin'));
    expect(find.text('Bevorstehend'), findsOneWidget);
  });

  testWidgets('turns the pages of the calendar', (tester) async {
    await openPage(tester);
    expect(find.text('Juni 2026'), findsOneWidget);
    // Weeks start on Monday, and June 1, 2026 is one.
    expect(
      tester.getCenter(find.text('1')).dx,
      moreOrLessEquals(tester.getCenter(find.text('Mo')).dx, epsilon: 1),
    );

    await tap(tester, find.byTooltip('Nächster Monat'));
    expect(find.text('Juli 2026'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(
      tester.getCenter(find.text('1')).dx,
      moreOrLessEquals(tester.getCenter(find.text('Mi')).dx, epsilon: 1),
    );
  });

  testWidgets('asks for the pet if there are several', (tester) async {
    app.pets.pets = [pet('1', 'Peppy'), pet('2', 'Klara')];
    await openPage(tester);
    await tap(tester, find.byTooltip('Termin hinzufügen'));
    await tester.enterText(field('Grund'), 'Kontrolle');
    await tester.enterText(field('Notizen'), 'Nüchtern kommen');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Bitte wähl ein Tier.'), findsOneWidget);

    await tap(tester, find.text('Klara'));
    await tap(tester, find.text('Speichern'));

    final created = app.appointments.appointments.single;
    expect(created.petId, '2');
    expect(created.details.notes, 'Nüchtern kommen');
  });

  testWidgets('photos are added and removed on saving', (tester) async {
    app.appointments.appointments = [
      appointment('Kontrolle', DateTime(2026, 6, 20), photoIds: ['a', 'b']),
    ];
    app.photoPicker.photo = Uint8List(3);
    await openPage(tester);
    expect(find.text('2 Bilder'), findsOneWidget);
    await tap(tester, find.text('Peppy · Kontrolle'));

    await tap(tester, find.byTooltip('Foto entfernen').first);
    await tap(tester, find.byTooltip('Bild hinzufügen'));
    await tap(tester, find.text('Foto aufnehmen'));
    expect(app.appointments.appointments.single.photoIds, ['a', 'b']);

    await tap(tester, find.text('Speichern'));
    expect(app.appointments.appointments.single.photoIds, ['b', 'photo-0']);
  });

  testWidgets('a failed upload can be repeated without a second appointment', (
    tester,
  ) async {
    app.photoPicker.photo = Uint8List(3);
    app.appointments.photosFail = true;
    await openPage(tester);
    await tap(tester, find.byTooltip('Termin hinzufügen'));
    await tester.enterText(field('Grund'), 'Kontrolle');
    await tap(tester, find.byTooltip('Bild hinzufügen'));
    await tap(tester, find.text('Foto aufnehmen'));
    await tap(tester, find.text('Speichern'));
    expect(find.textContaining('Speichern hat nicht geklappt'), findsOneWidget);

    app.appointments.photosFail = false;
    await tap(tester, find.text('Speichern'));

    expect(app.appointments.appointments, hasLength(1));
    expect(app.appointments.appointments.single.photoIds, ['photo-0']);
  });

  testWidgets('the pet page shows only its own appointments', (tester) async {
    app.pets.pets = [pet('1', 'Peppy'), pet('2', 'Klara')];
    app.appointments.appointments = [
      appointment('Kontrolle', DateTime(2026, 6, 20)),
      appointment('Blutbild', DateTime(2026, 6, 21), petId: '2'),
    ];
    await app.pump(tester);
    await tap(tester, find.text('Peppy'));

    expect(find.text('Arzttermine'), findsOneWidget);
    expect(find.text('Kontrolle'), findsOneWidget);
    expect(find.text('Blutbild'), findsNothing);
  });

  testWidgets('needs a pet first', (tester) async {
    app.pets.pets = [];
    await openPage(tester);

    expect(find.textContaining('Leg zuerst ein Tier an'), findsOneWidget);
    expect(find.byTooltip('Termin hinzufügen'), findsNothing);
  });
}
