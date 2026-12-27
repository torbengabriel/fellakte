import 'package:fellakte/core/calendar.dart';
import 'package:fellakte/features/medications/model/dosage.dart';
import 'package:fellakte/features/medications/model/medication.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 6, 15);

  MedicationDetails everyFourDays({DateTime? endsOn}) => MedicationDetails(
    name: 'Beispielmittel',
    form: DosageForm.tablet,
    doseAmount: 0.25,
    doseUnit: DoseUnit.piece,
    intervalDays: 4,
    times: const ['08:00'],
    startsOn: start,
    endsOn: endsOn,
  );

  test('next intake day counts from the start', () {
    DateTime? next(int day) =>
        everyFourDays().nextIntakeDay(addDays(start, day));

    expect(next(-10), start);
    expect(next(0), start);
    expect(next(1), addDays(start, 4));
    expect(next(4), addDays(start, 4));
    expect(next(5), addDays(start, 8));
  });

  test('next intake day is right across daylight saving time', () {
    // 368 days, a multiple of four, with two changes in between.
    expect(
      everyFourDays().nextIntakeDay(DateTime(2027, 6, 18)),
      DateTime(2027, 6, 18),
    );
  });

  test('there is no intake day after the end', () {
    final medication = everyFourDays(endsOn: addDays(start, 7));

    expect(medication.nextIntakeDay(addDays(start, 4)), addDays(start, 4));
    expect(medication.nextIntakeDay(addDays(start, 5)), isNull);
  });

  test('survives the way to the API and back', () {
    final json = everyFourDays(endsOn: DateTime(2026, 7, 1)).toJson();
    expect(json, {
      'name': 'Beispielmittel',
      'form': 'tablet',
      'doseAmount': 0.25,
      'doseUnit': 'piece',
      'intervalDays': 4,
      'times': ['08:00'],
      'startsOn': '2026-06-15',
      'endsOn': '2026-07-01',
    });

    final read = Medication.fromJson({'id': '1', ...json});
    expect(read.details.toJson(), json);
  });
}
