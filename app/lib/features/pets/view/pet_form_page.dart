import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/page_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pets_controller.dart';
import '../model/pet.dart';
import '../model/species.dart';
import 'pet_labels.dart';

/// Creates a pet, or edits [pet] if one is given.
class PetFormPage extends ConsumerStatefulWidget {
  const PetFormPage({super.key, this.pet});

  final Pet? pet;

  static Future<void> open(BuildContext context, {Pet? pet}) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => PetFormPage(pet: pet)));

  @override
  ConsumerState<PetFormPage> createState() => _PetFormPageState();
}

class _PetFormPageState extends ConsumerState<PetFormPage> {
  static const _maxTextLength = 100;
  static final _chipNumberPattern = RegExp(r'^\d{15}$');

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: _initial?.name);
  late final _breed = TextEditingController(text: _initial?.breed);
  late final _chipNumber = TextEditingController(text: _initial?.chipNumber);
  late Species? _species = _initial?.species;
  late DateTime? _dateOfBirth = _initial?.dateOfBirth;
  bool _busy = false;

  PetDetails? get _initial => widget.pet?.details;

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _chipNumber.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pet = widget.pet;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pet == null ? l10n.addPet : l10n.editPet,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (pet != null)
            IconButton(
              onPressed: _busy ? null : () => _delete(pet),
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: _maxTextLength,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.name,
                      counterText: '',
                    ),
                    validator: (value) =>
                        _trimToNull(value) == null ? l10n.nameRequired : null,
                  ),
                  _SpeciesField(
                    initialValue: _species,
                    onChanged: (species) => _species = species,
                  ),
                  TextFormField(
                    controller: _breed,
                    maxLength: _maxTextLength,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.breed,
                      helperText: l10n.optional,
                      counterText: '',
                    ),
                  ),
                  _DateField(
                    label: l10n.dateOfBirth,
                    value: _dateOfBirth,
                    onChanged: (date) => setState(() => _dateOfBirth = date),
                  ),
                  TextFormField(
                    controller: _chipNumber,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.chipNumber,
                      helperText: l10n.optional,
                    ),
                    validator: (value) {
                      final number = _normalizeChipNumber(value);
                      return number == null ||
                              _chipNumberPattern.hasMatch(number)
                          ? null
                          : l10n.chipNumberInvalid;
                    },
                  ),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final details = PetDetails(
      name: _name.text.trim(),
      species: _species!,
      breed: _trimToNull(_breed.text),
      dateOfBirth: _dateOfBirth,
      chipNumber: _normalizeChipNumber(_chipNumber.text),
    );
    final pets = ref.read(petsProvider.notifier);

    await _run(
      () => switch (widget.pet) {
        final pet? => pets.edit(pet.id, details),
        null => pets.create(details),
      },
      errorMessage: AppLocalizations.of(context).savingFailed,
    );
  }

  Future<void> _delete(Pet pet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(pet.details.name),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    await _run(
      () => ref.read(petsProvider.notifier).delete(pet.id),
      errorMessage: AppLocalizations.of(context).deletingFailed,
    );
  }

  /// Closes the page if [action] succeeds, otherwise shows [errorMessage].
  Future<void> _run(
    Future<void> Function() action, {
    required String errorMessage,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Exception {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  static String? _trimToNull(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Chip numbers are often printed in groups, e.g. "276 0981 0123 4567".
  static String? _normalizeChipNumber(String? value) =>
      _trimToNull(value?.replaceAll(' ', ''));
}

class _SpeciesField extends FormField<Species> {
  _SpeciesField({super.initialValue, required ValueChanged<Species> onChanged})
    : super(
        validator: (value) => value == null ? '' : null,
        builder: (field) {
          final context = field.context;
          final l10n = AppLocalizations.of(context);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text(
                l10n.species,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final species in Species.values)
                    ChoiceChip(
                      avatar: SvgPicture.asset(
                        species.trackAsset,
                        excludeFromSemantics: true,
                      ),
                      label: Text(l10n.speciesLabel(species)),
                      labelStyle: const TextStyle(
                        fontSize: 15,
                        color: AppColors.text,
                      ),
                      showCheckmark: false,
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.primaryLight,
                      side: BorderSide(
                        width: 2,
                        color: field.value == species
                            ? AppColors.primary
                            : Colors.transparent,
                      ),
                      selected: field.value == species,
                      onSelected: (_) {
                        field.didChange(species);
                        onChanged(species);
                      },
                    ),
                ],
              ),
              if (field.hasError && field.value == null)
                Text(
                  l10n.speciesRequired,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
            ],
          );
        },
      );
}

class _DateField extends ConsumerWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _pick(context, ref.read(todayProvider)()),
        child: InputDecorator(
          isEmpty: value == null,
          decoration: InputDecoration(
            labelText: label,
            helperText: l10n.optional,
            suffixIcon: value == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    onPressed: () => onChanged(null),
                    tooltip: l10n.clear,
                    icon: const Icon(Icons.close),
                  ),
          ),
          child: switch (value) {
            final date? => Text(
              DateFormat.yMMMMd(l10n.localeName).format(date),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            null => null,
          },
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? today,
      // Some parrots and tortoises get very old.
      firstDate: DateTime(today.year - 150),
      lastDate: today,
      initialDatePickerMode: value == null
          ? DatePickerMode.year
          : DatePickerMode.day,
    );
    if (picked != null) {
      onChanged(picked);
    }
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.deletePetTitle(name)),
      content: Text(l10n.deletePetMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
