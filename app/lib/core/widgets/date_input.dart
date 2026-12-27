import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// A day, chosen in a calendar. It can be cleared if it [isOptional].
class DateInput extends FormField<DateTime> {
  DateInput({
    super.key,
    required String label,
    required DateTime? value,
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime suggestedDate,
    required ValueChanged<DateTime?> onChanged,
    bool isOptional = false,
    bool startWithYear = false,
    super.validator,
  }) : super(
         initialValue: value,
         builder: (field) {
           final context = field.context;
           final l10n = AppLocalizations.of(context);
           final date = field.value;

           void change(DateTime? date) {
             field.didChange(date);
             onChanged(date);
           }

           Future<void> pick() async {
             final initial = date ?? suggestedDate;
             final picked = await showDatePicker(
               context: context,
               initialDate: initial.isBefore(firstDate)
                   ? firstDate
                   : initial.isAfter(lastDate)
                   ? lastDate
                   : initial,
               firstDate: firstDate,
               lastDate: lastDate,
               initialDatePickerMode: startWithYear && date == null
                   ? DatePickerMode.year
                   : DatePickerMode.day,
             );
             if (picked != null) {
               change(picked);
             }
           }

           return Semantics(
             button: true,
             child: InkWell(
               borderRadius: BorderRadius.circular(16),
               onTap: pick,
               child: InputDecorator(
                 isEmpty: date == null,
                 decoration: InputDecoration(
                   labelText: label,
                   helperText: isOptional ? l10n.optional : null,
                   errorText: field.errorText,
                   suffixIcon: isOptional && date != null
                       ? IconButton(
                           onPressed: () => change(null),
                           tooltip: l10n.clear,
                           icon: const Icon(Icons.close),
                         )
                       : const Icon(Icons.calendar_today_outlined),
                 ),
                 child: date == null
                     ? null
                     : Text(
                         DateFormat.yMMMMd(l10n.localeName).format(date),
                         style: Theme.of(context).textTheme.bodyLarge,
                       ),
               ),
             ),
           );
         },
       );
}
