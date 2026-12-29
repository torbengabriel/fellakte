import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import '../../../core/calendar.dart';
import '../../../core/widgets/record_section.dart';
import '../../../l10n/app_localizations.dart';
import '../data/appointments_provider.dart';
import '../model/appointment.dart';
import 'appointment_card.dart';
import 'appointment_form_page.dart';

/// The appointments of one pet.
class AppointmentsSection extends ConsumerWidget {
  const AppointmentsSection({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider)();

    return RecordSection<Appointment>(
      title: l10n.vetAppointments,
      records: ref.watch(appointmentsProvider).whenData((appointments) {
        final own = [
          for (final item in appointments)
            if (item.petId == petId) item,
        ];
        return AppointmentSchedule(own, today).all;
      }),
      emptyText: l10n.noAppointments,
      addLabel: l10n.addAppointment,
      onAdd: () => AppointmentFormPage.open(context, petId: petId),
      onRetry: () => ref.invalidate(appointmentsProvider),
      itemBuilder: (appointment) => AppointmentCard(
        appointment,
        isPast: appointment.details.date.isBefore(today),
        onTap: () =>
            AppointmentFormPage.open(context, appointment: appointment),
      ),
    );
  }
}
