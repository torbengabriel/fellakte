import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/daily_reminders.dart';
import 'reminder_repository.dart';

final remindersProvider =
    AsyncNotifierProvider<RemindersController, DailyReminders>(
      RemindersController.new,
    );

/// The reminders for today. Must be invalidated when a plan or record changes.
class RemindersController extends AsyncNotifier<DailyReminders> {
  @override
  Future<DailyReminders> build() =>
      ref.watch(reminderRepositoryProvider).today();

  /// [date] is the day the dose was shown for, also if it is past midnight now.
  Future<void> setGiven(
    DoseReminder dose,
    DateTime date, {
    required bool given,
  }) async {
    final repository = ref.read(reminderRepositoryProvider);
    await (given
        ? repository.markAsGiven(dose, date)
        : repository.markAsOpen(dose, date));
    ref.invalidateSelf();
  }
}
