import 'package:fellakte/core/calendar.dart';
import 'package:fellakte/features/vaccinations/model/vaccination.dart';
import 'package:fellakte/features/vaccinations/model/vaccination_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 6, 15);

  Vaccination vaccination(DateTime? validUntil, {DateTime? on}) => Vaccination(
    id: '1',
    details: VaccinationDetails(
      vaccine: 'Tollwut',
      vaccinatedOn: on ?? DateTime(2025, 6, 1),
      validUntil: validUntil,
    ),
  );

  VaccinationStatus status(DateTime? validUntil) {
    final item = vaccination(validUntil);
    return VaccinationStatus.of(item, [item], today);
  }

  test('depends on the end of the protection', () {
    expect(status(null), VaccinationStatus.valid);
    expect(status(addDays(today, 31)), VaccinationStatus.valid);
    expect(status(addDays(today, 30)), VaccinationStatus.expiresSoon);
    expect(status(today), VaccinationStatus.expiresSoon);
    expect(status(addDays(today, -1)), VaccinationStatus.expired);
  });

  test('a booster replaces the older vaccination', () {
    final old = vaccination(DateTime(2026, 1, 1));
    final booster = Vaccination(
      id: '2',
      details: VaccinationDetails(
        vaccine: 'tollwut',
        vaccinatedOn: DateTime(2026, 1, 1),
        validUntil: DateTime(2029, 1, 1),
      ),
    );
    final record = [booster, old];

    expect(
      VaccinationStatus.of(old, record, today),
      VaccinationStatus.replaced,
    );
    expect(
      VaccinationStatus.of(booster, record, today),
      VaccinationStatus.valid,
    );
  });
}
