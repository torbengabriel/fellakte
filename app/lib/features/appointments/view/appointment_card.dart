import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../model/appointment.dart';

/// Shows an appointment, with [petName] where several pets are listed.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard(
    this.appointment, {
    super.key,
    required this.isPast,
    required this.onTap,
    this.petName,
  });

  final Appointment appointment;
  final bool isPast;
  final VoidCallback onTap;
  final String? petName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = appointment.details;
    final photos = appointment.photoIds.length;
    const mutedStyle = TextStyle(fontSize: 15, color: AppColors.textMuted);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(
            [?petName, details.reason].join(' · '),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Text(
            [
              DateFormat.yMMMEd(l10n.localeName).format(details.date),
              if (details.time case final time?) l10n.timesLabel(time),
            ].join(' · '),
            style: isPast
                ? mutedStyle
                : const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          if (details.veterinarian case final name?)
            Text(name, style: mutedStyle),
          if (details.notes case final notes?)
            Text(
              notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: mutedStyle,
            ),
          if (photos > 0) Text(l10n.photoCount(photos), style: mutedStyle),
        ],
      ),
    );
  }
}
