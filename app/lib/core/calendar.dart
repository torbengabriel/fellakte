import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current day. A provider, so that tests can set it.
final todayProvider = Provider<DateTime Function()>((ref) {
  return () => dateOnly(DateTime.now());
});

/// The current moment. A provider for the same reason.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Formats a day the way the API expects it, e.g. 2026-06-15.
String toIsoDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

/// Reads an optional day or moment from an answer of the API.
DateTime? parseDate(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// Days from [start] to [end], not affected by daylight saving time.
int daysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);
