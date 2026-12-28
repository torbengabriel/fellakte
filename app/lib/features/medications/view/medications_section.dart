import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/record_section.dart';
import '../../../l10n/app_localizations.dart';
import '../../reminders/data/reminders_controller.dart';
import '../data/medications_controller.dart';
import '../model/medication.dart';
import 'medication_form_page.dart';
import 'medication_labels.dart';

class MedicationsSection extends ConsumerWidget {
  const MedicationsSection({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider)();
    final reminders = ref.watch(remindersProvider).value;

    return RecordSection<Medication>(
      title: l10n.medicationPlan,
      records: ref.watch(medicationsProvider(petId)),
      emptyText: l10n.noMedications,
      addLabel: l10n.addMedication,
      onAdd: () => MedicationFormPage.open(context, petId),
      onRetry: () => ref.invalidate(medicationsProvider(petId)),
      itemBuilder: (medication) => _MedicationCard(
        medication.details,
        today: today,
        isDone: reminders?.isDone(medication.id) ?? false,
        onTap: () =>
            MedicationFormPage.open(context, petId, medication: medication),
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard(
    this.medication, {
    required this.today,
    required this.isDone,
    required this.onTap,
  });

  final MedicationDetails medication;
  final DateTime today;

  /// Whether all doses of today were given.
  final bool isDone;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = medication.nextIntakeDay(today);
    final isDue = next == today && !isDone;
    const detailStyle = TextStyle(fontSize: 15, color: AppColors.textMuted);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(
            medication.name,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Text(
            l10n.doseLabel(
              medication.doseAmount,
              medication.doseUnit,
              medication.form,
            ),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          Text(l10n.scheduleLabel(medication), style: detailStyle),
          Text(
            switch (next) {
              null => l10n.medicationEnded,
              _ when isDue => l10n.dueToday,
              _ when isDone => l10n.givenToday,
              final day => l10n.nextIntake(
                DateFormat.MMMEd(l10n.localeName).format(day),
              ),
            },
            style: isDue
                ? detailStyle.copyWith(
                    color: AppColors.alert,
                    fontWeight: FontWeight.w600,
                  )
                : detailStyle,
          ),
        ],
      ),
    );
  }
}
