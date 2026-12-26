import 'package:fellakte/features/pets/model/age.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  (int, int) age(DateTime birth, DateTime today) {
    final age = Age.between(birth, today);
    return (age.years, age.months);
  }

  final birth = DateTime(2021, 5, 14);

  test('a year is completed on the birthday, not before', () {
    expect(age(birth, DateTime(2026, 5, 13)), (4, 11));
    expect(age(birth, DateTime(2026, 5, 14)), (5, 0));
  });

  test('counts completed months across the turn of the year', () {
    expect(age(DateTime(2025, 11, 20), DateTime(2026, 2, 19)), (0, 2));
    expect(age(DateTime(2025, 11, 20), DateTime(2026, 2, 20)), (0, 3));
  });

  test('is zero on the day of birth', () {
    expect(age(birth, birth), (0, 0));
  });
}
