/// Reads and writes amounts the way people do: "1/4", "1 1/2" or "0,5".
abstract final class DoseAmount {
  static const max = 10000;

  /// The fractions a tablet can sensibly be split into.
  static const _denominators = [2, 3, 4, 8];

  static final _fraction = RegExp(r'^(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)$');
  static final _decimal = RegExp(r'^(\d+)(?:([.,])(\d{1,3}))?$');

  /// Returns null if [text] is not a clear, valid amount.
  static double? parse(String text) {
    final trimmed = text.trim();
    final amount = _parseFraction(trimmed) ?? _parseDecimal(trimmed);
    return amount == null || amount <= 0 || amount > max ? null : amount;
  }

  static double? _parseFraction(String text) {
    final match = _fraction.firstMatch(text);
    if (match == null) {
      return null;
    }
    final whole = int.tryParse(match[1] ?? '0');
    final numerator = int.tryParse(match[2]!);
    final denominator = int.tryParse(match[3]!);
    if (whole == null ||
        numerator == null ||
        !_denominators.contains(denominator)) {
      return null;
    }
    return _round(whole + numerator / denominator!);
  }

  static double? _parseDecimal(String text) {
    final match = _decimal.firstMatch(text);
    if (match == null) {
      return null;
    }
    final [whole!, separator, decimals] = match.groups([1, 2, 3]);
    // "1.000" can mean one or one thousand. Never guess a dose.
    if (separator == '.' && decimals!.length == 3 && int.parse(whole) != 0) {
      return null;
    }
    return double.parse('$whole.${decimals ?? 0}');
  }

  /// Fractions are used for things that are split, but not for e.g. "2,5 ml".
  static String format(double amount, {required bool asFraction}) {
    final whole = amount.floor();
    final rest = _round(amount - whole);
    if (rest == 0) {
      return '$whole';
    }
    if (asFraction) {
      for (final denominator in _denominators) {
        for (var numerator = 1; numerator < denominator; numerator++) {
          if (_round(numerator / denominator) == rest) {
            final fraction = '$numerator/$denominator';
            return whole == 0 ? fraction : '$whole $fraction';
          }
        }
      }
    }
    return '$amount'.replaceAll('.', ',');
  }

  /// The backend stores three decimal places, so 1/3 becomes 0.333.
  static double _round(double value) => (value * 1000).round() / 1000;
}
