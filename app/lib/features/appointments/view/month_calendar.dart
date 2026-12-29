import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../l10n/app_localizations.dart';

/// One month with a dot below every day that is marked.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.selectedDay,
    required this.markedDays,
    required this.onMonthChanged,
    required this.onDayTapped,
  });

  /// The first day of the month.
  final DateTime month;

  final DateTime today;
  final DateTime? selectedDay;
  final Set<DateTime> markedDays;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDayTapped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 0 is Sunday, both here and after the calculation with weekday below.
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leadingDays = (month.weekday - firstWeekday) % 7;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final weeks = ((leadingDays + daysInMonth) / 7).ceil();
    final firstCell = addDays(month, -leadingDays);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => _changeMonth(-1),
              tooltip: l10n.previousMonth,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(l10n.localeName).format(month),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: () => _changeMonth(1),
              tooltip: l10n.nextMonth,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    DateFormat.E(l10n.localeName)
                        .format(addDays(firstCell, i))
                        .replaceAll('.', ''),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _buildCell(addDays(firstCell, week * 7 + i))),
            ],
          ),
      ],
    );
  }

  Widget _buildCell(DateTime day) => day.month == month.month
      ? _Day(
          day,
          isToday: day == today,
          isSelected: day == selectedDay,
          isMarked: markedDays.contains(day),
          onTap: () => onDayTapped(day),
        )
      : const SizedBox(height: _Day.height);

  void _changeMonth(int months) =>
      onMonthChanged(DateTime(month.year, month.month + months));
}

class _Day extends StatelessWidget {
  const _Day(
    this.day, {
    required this.isToday,
    required this.isSelected,
    required this.isMarked,
    required this.onTap,
  });

  static const height = 46.0;

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final bool isMarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isSelected
        ? AppColors.background
        : isToday
        ? AppColors.alert
        : AppColors.text;

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        DateFormat.yMMMMd(l10n.localeName).format(day),
        if (isMarked) l10n.hasAppointments,
      ].join(', '),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          height: height,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: isToday || isMarked
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: color,
                    ),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: !isMarked
                          ? Colors.transparent
                          : isSelected
                          ? AppColors.background
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
