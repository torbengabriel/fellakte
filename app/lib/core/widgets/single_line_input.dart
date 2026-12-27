import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../text.dart';

/// A single line of text. Without [requiredMessage] it may stay empty.
class SingleLineInput extends StatelessWidget {
  const SingleLineInput({
    super.key,
    required this.controller,
    required this.label,
    this.maxLength = 100,
    this.capitalization = TextCapitalization.words,
    this.requiredMessage,
  });

  final TextEditingController controller;
  final String label;
  final int maxLength;
  final TextCapitalization capitalization;
  final String? requiredMessage;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    maxLength: maxLength,
    textCapitalization: capitalization,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(
      labelText: label,
      helperText: requiredMessage == null
          ? AppLocalizations.of(context).optional
          : null,
      counterText: '',
    ),
    validator: (value) => trimToNull(value) == null ? requiredMessage : null,
  );
}
