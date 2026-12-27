import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/record_section.dart';
import '../../../l10n/app_localizations.dart';
import '../data/vaccinations_controller.dart';
import '../model/vaccination.dart';
import '../model/vaccination_status.dart';
import 'vaccination_form_page.dart';

class VaccinationsSection extends ConsumerWidget {
  const VaccinationsSection({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider)();
    final vaccinations = ref.watch(vaccinationsProvider(petId));

    return RecordSection<Vaccination>(
      title: l10n.vaccinationRecord,
      records: vaccinations,
      emptyText: l10n.noVaccinations,
      addLabel: l10n.addVaccination,
      onAdd: () => VaccinationFormPage.open(context, petId),
      onRetry: () => ref.invalidate(vaccinationsProvider(petId)),
      itemBuilder: (vaccination) => _VaccinationCard(
        vaccination,
        status: VaccinationStatus.of(
          vaccination,
          vaccinations.requireValue,
          today,
        ),
        onTap: () =>
            VaccinationFormPage.open(context, petId, vaccination: vaccination),
      ),
    );
  }
}

class _VaccinationCard extends StatelessWidget {
  const _VaccinationCard(
    this.vaccination, {
    required this.status,
    required this.onTap,
  });

  final Vaccination vaccination;
  final VaccinationStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = vaccination.details;
    final format = DateFormat.yMd(l10n.localeName);
    final needsAttention =
        status == VaccinationStatus.expired ||
        status == VaccinationStatus.expiresSoon;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(
            details.vaccine,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Text(
            [
              l10n.vaccinatedOnLabel(format.format(details.vaccinatedOn)),
              ?details.veterinarian,
            ].join(' · '),
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          ),
          if (_statusText(l10n, format) case final text?)
            Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: needsAttention ? FontWeight.w600 : null,
                color: needsAttention ? AppColors.alert : AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }

  String? _statusText(AppLocalizations l10n, DateFormat format) {
    if (status == VaccinationStatus.replaced) {
      return l10n.vaccinationReplaced;
    }
    final validUntil = vaccination.details.validUntil;
    if (validUntil == null) {
      return null;
    }
    final date = format.format(validUntil);
    return switch (status) {
      VaccinationStatus.expired => l10n.expiredOn(date),
      VaccinationStatus.expiresSoon => l10n.expiresSoonOn(date),
      _ => l10n.validUntilLabel(date),
    };
  }
}
