import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Lets the user pick a time. The result has the form "HH:mm", like in the API.
Future<String?> pickTime(BuildContext context, {String? initial}) async {
  final [hour, minute] = (initial ?? '08:00')
      .split(':')
      .map(int.parse)
      .toList();
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: hour, minute: minute),
  );
  return picked == null
      ? null
      : '${picked.hour.toString().padLeft(2, '0')}:'
            '${picked.minute.toString().padLeft(2, '0')}';
}

/// An optional time of the day as "HH:mm".
class TimeInput extends StatelessWidget {
  const TimeInput({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final time = await pickTime(context, initial: value);
          if (time != null) {
            onChanged(time);
          }
        },
        child: InputDecorator(
          isEmpty: value == null,
          decoration: InputDecoration(
            labelText: label,
            helperText: l10n.optional,
            suffixIcon: value == null
                ? const Icon(Icons.schedule)
                : IconButton(
                    onPressed: () => onChanged(null),
                    tooltip: l10n.clear,
                    icon: const Icon(Icons.close),
                  ),
          ),
          child: switch (value) {
            final time? => Text(
              time,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            null => null,
          },
        ),
      ),
    );
  }
}
