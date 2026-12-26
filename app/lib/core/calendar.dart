import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current day. A provider, so that tests can set it.
final todayProvider = Provider<DateTime Function()>((ref) {
  return () => dateOnly(DateTime.now());
});

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Formats a day the way the API expects it, e.g. 2026-06-15.
String toIsoDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';
