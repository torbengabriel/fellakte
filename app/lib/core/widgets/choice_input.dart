import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// One of several options, shown as chips.
class ChoiceInput<T> extends FormField<T> {
  ChoiceInput({
    super.key,
    required String label,
    required T? value,
    required List<T> options,
    required String Function(T option) optionLabel,
    required ValueChanged<T> onChanged,
    Widget Function(T option)? optionIcon,
    String? requiredMessage,
  }) : super(
         initialValue: value,
         validator: (value) => value == null ? requiredMessage : null,
         builder: (field) => Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           spacing: 10,
           children: [
             InputLabel(label),
             Wrap(
               spacing: 8,
               runSpacing: 8,
               children: [
                 for (final option in options)
                   ChoiceChip(
                     avatar: optionIcon?.call(option),
                     label: Text(optionLabel(option)),
                     labelStyle: const TextStyle(
                       fontSize: 15,
                       color: AppColors.text,
                     ),
                     showCheckmark: false,
                     backgroundColor: AppColors.surface,
                     selectedColor: AppColors.primaryLight,
                     side: BorderSide(
                       width: 2,
                       color: field.value == option
                           ? AppColors.primary
                           : Colors.transparent,
                     ),
                     selected: field.value == option,
                     onSelected: (_) {
                       field.didChange(option);
                       onChanged(option);
                     },
                   ),
               ],
             ),
             if (field.errorText case final error?)
               Text(
                 error,
                 style: TextStyle(
                   fontSize: 12,
                   color: Theme.of(field.context).colorScheme.error,
                 ),
               ),
           ],
         ),
       );
}

/// Heading above an input that has no label of its own.
class InputLabel extends StatelessWidget {
  const InputLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  );
}
