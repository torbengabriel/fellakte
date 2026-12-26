/// Age in completed years and months.
class Age {
  const Age._(this._totalMonths);

  factory Age.between(DateTime birth, DateTime today) {
    var months =
        (today.year - birth.year) * DateTime.monthsPerYear +
        today.month -
        birth.month;
    if (today.day < birth.day) {
      months--;
    }
    return Age._(months < 0 ? 0 : months);
  }

  final int _totalMonths;

  int get years => _totalMonths ~/ DateTime.monthsPerYear;

  /// Months since the last birthday.
  int get months => _totalMonths % DateTime.monthsPerYear;
}
