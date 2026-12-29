import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/page_width.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/headings.dart';
import '../../../l10n/app_localizations.dart';
import '../../pets/data/pets_controller.dart';
import '../data/appointments_provider.dart';
import '../model/appointment.dart';
import 'appointment_card.dart';
import 'appointment_form_page.dart';
import 'month_calendar.dart';

/// The appointments of all pets, as a calendar and as a list.
class AppointmentsPage extends ConsumerStatefulWidget {
  const AppointmentsPage({super.key});

  @override
  ConsumerState<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends ConsumerState<AppointmentsPage> {
  static const _mutedStyle = TextStyle(
    fontSize: 15,
    color: AppColors.textMuted,
  );

  /// Null shows the month of today.
  DateTime? _month;

  /// Null shows all appointments instead of those of one day.
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider)();
    final pets = ref.watch(petsProvider).value ?? const [];

    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(appointmentsProvider);
              // Errors are shown by the page itself.
              await ref
                  .read(appointmentsProvider.future)
                  .then((_) {}, onError: (_) {});
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Row(
                  children: [
                    Expanded(child: PageHeading(l10n.appointments)),
                    if (pets.isNotEmpty)
                      IconButton.filled(
                        onPressed: () => AppointmentFormPage.open(
                          context,
                          date: _selectedDay,
                        ),
                        tooltip: l10n.addAppointment,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.text,
                          minimumSize: const Size.square(48),
                        ),
                        icon: const Icon(Icons.add),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                AsyncContent(
                  value: ref.watch(appointmentsProvider),
                  onRetry: () => ref.invalidate(appointmentsProvider),
                  builder: (appointments) => [
                    MonthCalendar(
                      month: _month ?? DateTime(today.year, today.month),
                      today: today,
                      selectedDay: _selectedDay,
                      markedDays: {
                        for (final item in appointments) item.details.date,
                      },
                      onMonthChanged: (month) => setState(() {
                        _month = month;
                        _selectedDay = null;
                      }),
                      // Tapping the same day again shows everything.
                      onDayTapped: (day) => setState(
                        () => _selectedDay = day == _selectedDay ? null : day,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (pets.isEmpty)
                      Text(l10n.addPetFirst, style: _mutedStyle)
                    else if (_selectedDay case final day?)
                      ..._buildDay(day, appointments, today)
                    else
                      ..._buildAll(appointments, today),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDay(
    DateTime day,
    List<Appointment> appointments,
    DateTime today,
  ) {
    final l10n = AppLocalizations.of(context);
    final ofDay = appointments.where((item) => item.details.date == day);

    return [
      SectionHeading(DateFormat.MMMMEEEEd(l10n.localeName).format(day)),
      const SizedBox(height: 12),
      if (ofDay.isEmpty) Text(l10n.noAppointmentsOnDay, style: _mutedStyle),
      for (final item in ofDay) _buildCard(item, today),
    ];
  }

  List<Widget> _buildAll(List<Appointment> appointments, DateTime today) {
    final l10n = AppLocalizations.of(context);
    final schedule = AppointmentSchedule(appointments, today);

    return [
      SectionHeading(l10n.upcoming),
      const SizedBox(height: 12),
      if (schedule.upcoming.isEmpty)
        Text(l10n.noUpcomingAppointments, style: _mutedStyle),
      for (final item in schedule.upcoming) _buildCard(item, today),
      if (schedule.past.isNotEmpty) ...[
        const SizedBox(height: 16),
        SectionHeading(l10n.past),
        const SizedBox(height: 12),
        for (final item in schedule.past) _buildCard(item, today),
      ],
    ];
  }

  Widget _buildCard(Appointment appointment, DateTime today) => AppointmentCard(
    appointment,
    petName: ref
        .watch(petsProvider)
        .value
        ?.where((pet) => pet.id == appointment.petId)
        .firstOrNull
        ?.details
        .name,
    isPast: appointment.details.date.isBefore(today),
    onTap: () => AppointmentFormPage.open(context, appointment: appointment),
  );
}
