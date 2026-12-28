import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/page_width.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/headings.dart';
import '../../../l10n/app_localizations.dart';
import '../../medications/view/medication_labels.dart';
import '../../pets/data/pets_controller.dart';
import '../../pets/view/pet_page.dart';
import '../data/reminders_controller.dart';
import '../model/daily_reminders.dart';

/// What has to be done today, for all pets.
class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(remindersProvider);
              // Errors are shown by the page itself.
              await ref
                  .read(remindersProvider.future)
                  .then((_) {}, onError: (_) {});
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                PageHeading(l10n.today),
                const SizedBox(height: 4),
                AsyncContent(
                  value: ref.watch(remindersProvider),
                  onRetry: () => ref.invalidate(remindersProvider),
                  builder: (reminders) => [
                    Text(
                      DateFormat.MMMMEEEEd(l10n.localeName)
                          .format(reminders.date),
                      style: _mutedStyle,
                    ),
                    const SizedBox(height: 24),
                    SectionHeading(l10n.medicationPlan),
                    const SizedBox(height: 12),
                    if (reminders.doses.isEmpty)
                      Text(l10n.noDosesToday, style: _mutedStyle)
                    else if (reminders.openDoses == 0) ...[
                      Text(l10n.allDosesGiven, style: _mutedStyle),
                      const SizedBox(height: 12),
                    ],
                    for (final dose in reminders.doses)
                      _DoseCard(dose, date: reminders.date),
                    if (reminders.vaccinations.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      SectionHeading(l10n.vaccinations),
                      const SizedBox(height: 12),
                      for (final vaccination in reminders.vaccinations)
                        _VaccinationCard(vaccination),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _titleStyle = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);
const _mutedStyle = TextStyle(fontSize: 15, color: AppColors.textMuted);

/// A dose with a check mark. Tapping it again takes the mark back.
class _DoseCard extends ConsumerWidget {
  const _DoseCard(this.dose, {required this.date});

  final DoseReminder dose;
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final amount = l10n.doseLabel(dose.doseAmount, dose.doseUnit, dose.form);

    return MergeSemantics(
      child: Semantics(
        checked: dose.isGiven,
        child: AppCard(
          onTap: () => _toggle(context, ref),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                dose.isGiven
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 32,
                color: dose.isGiven ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      dose.name,
                      style: dose.isGiven
                          ? _titleStyle.copyWith(color: AppColors.textMuted)
                          : _titleStyle,
                    ),
                    Text('${dose.petName} · $amount', style: _mutedStyle),
                    if (dose.givenAt case final givenAt?)
                      Text(
                        l10n.givenAt(
                          DateFormat.Hm(l10n.localeName).format(givenAt),
                        ),
                        style: _mutedStyle,
                      ),
                  ],
                ),
              ),
              if (dose.time case final time?)
                Text(
                  time,
                  style: dose.isGiven
                      ? _titleStyle.copyWith(color: AppColors.textMuted)
                      : _titleStyle,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final errorMessage = AppLocalizations.of(context).savingFailed;

    try {
      await ref
          .read(remindersProvider.notifier)
          .setGiven(dose, date, given: !dose.isGiven);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}

class _VaccinationCard extends ConsumerWidget {
  const _VaccinationCard(this.vaccination);

  final VaccinationReminder vaccination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMd(l10n.localeName).format(vaccination.validUntil);

    return AppCard(
      onTap: () {
        final pet = ref
            .read(petsProvider)
            .value
            ?.where((pet) => pet.id == vaccination.petId)
            .firstOrNull;
        if (pet != null) {
          PetPage.open(context, pet);
        }
      },
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(vaccination.vaccine, style: _titleStyle),
                Text(vaccination.petName, style: _mutedStyle),
                Text(
                  vaccination.isExpired
                      ? l10n.expiredOn(date)
                      : l10n.expiresSoonOn(date),
                  style: _mutedStyle.copyWith(
                    color: AppColors.alert,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
