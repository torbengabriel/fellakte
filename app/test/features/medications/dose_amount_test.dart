import 'package:fellakte/features/medications/model/dose_amount.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parse', () {
    const valid = {
      '1/4': 0.25,
      ' 1 / 2 ': 0.5,
      '1 1/2': 1.5,
      '1/3': 0.333,
      '3/8': 0.375,
      '2': 2.0,
      '0,25': 0.25,
      '2.5': 2.5,
      '0.125': 0.125,
      '10000': 10000.0,
    };
    for (final MapEntry(key: text, value: amount) in valid.entries) {
      test('reads "$text"', () => expect(DoseAmount.parse(text), amount));
    }

    const invalid = [
      '',
      '0',
      '0/4',
      '-1',
      '1/0',
      '1/7',
      '0,3333',
      '1.000', // One or one thousand?
      '10001',
      '1/4 Tablette',
      '1,',
    ];
    for (final text in invalid) {
      test('rejects "$text"', () => expect(DoseAmount.parse(text), isNull));
    }
  });

  test('format uses fractions only where things are split', () {
    expect(DoseAmount.format(0.25, asFraction: true), '1/4');
    expect(DoseAmount.format(1.5, asFraction: true), '1 1/2');
    expect(DoseAmount.format(0.333, asFraction: true), '1/3');
    expect(DoseAmount.format(0.2, asFraction: true), '0,2');
    expect(DoseAmount.format(2, asFraction: true), '2');
    expect(DoseAmount.format(2.5, asFraction: false), '2,5');
  });

  test('every formatted fraction can be read again', () {
    for (final denominator in [2, 3, 4, 8]) {
      for (var numerator = 1; numerator < 3 * denominator; numerator++) {
        final amount = DoseAmount.parse('$numerator/$denominator')!;
        final text = DoseAmount.format(amount, asFraction: true);
        expect(DoseAmount.parse(text), amount, reason: text);
      }
    }
  });
}
