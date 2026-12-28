import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/calendar.dart';
import '../model/daily_reminders.dart';

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => ApiReminderRepository(ref.watch(apiClientProvider)),
);

abstract interface class ReminderRepository {
  Future<DailyReminders> today();
  Future<void> markAsGiven(DoseReminder dose, DateTime date);
  Future<void> markAsOpen(DoseReminder dose, DateTime date);
}

class ApiReminderRepository implements ReminderRepository {
  const ApiReminderRepository(this._api);

  final ApiClient _api;

  @override
  Future<DailyReminders> today() async => DailyReminders.fromJson(
    await _api.get('/api/reminders') as Map<String, Object?>,
  );

  @override
  Future<void> markAsGiven(DoseReminder dose, DateTime date) =>
      _api.put(_intakePath(dose, date));

  @override
  Future<void> markAsOpen(DoseReminder dose, DateTime date) =>
      _api.delete(_intakePath(dose, date));

  static String _intakePath(DoseReminder dose, DateTime date) {
    final path =
        '/api/pets/${dose.petId}/medications/${dose.medicationId}'
        '/intakes/${toIsoDate(date)}';
    return dose.time == null ? path : '$path?time=${dose.time}';
  }
}
