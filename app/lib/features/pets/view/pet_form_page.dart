import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/calendar.dart';
import '../../../core/text.dart';
import '../../../core/widgets/choice_input.dart';
import '../../../core/widgets/date_input.dart';
import '../../../core/widgets/record_form_page.dart';
import '../../../core/widgets/single_line_input.dart';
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

class _PetFormPageState extends RecordFormState<PetFormPage> {
  static final _chipNumberPattern = RegExp(r'^\d{15}$');

  late final _name = TextEditingController(text: _initial?.name);
  late final _breed = TextEditingController(text: _initial?.breed);
  late final _chipNumber = TextEditingController(text: _initial?.chipNumber);
  late Species? _species = _initial?.species;
  late DateTime? _dateOfBirth = _initial?.dateOfBirth;

  PetDetails? get _initial => widget.pet?.details;
  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _chipNumber.dispose();
    super.dispose();
  }

  @override
  String get title => canDelete ? _l10n.editPet : _l10n.addPet;

  @override
  bool get canDelete => widget.pet != null;

  @override
  DeleteQuestion get deleteQuestion => (
    title: _l10n.deleteTitle(_initial!.name),
    message: _l10n.deletePetMessage,
  );

  @override
  List<Widget> get fields {
    final today = ref.watch(todayProvider)();

    return [
      SingleLineInput(
        controller: _name,
        label: _l10n.name,
        requiredMessage: _l10n.nameRequired,
      ),
      ChoiceInput(
        label: _l10n.species,
        value: _species,
        options: Species.values,
        optionLabel: _l10n.speciesLabel,
        optionIcon: (species) =>
            SvgPicture.asset(species.trackAsset, excludeFromSemantics: true),
        onChanged: (species) => _species = species,
        requiredMessage: _l10n.speciesRequired,
      ),
      SingleLineInput(controller: _breed, label: _l10n.breed),
      DateInput(
        label: _l10n.dateOfBirth,
        value: _dateOfBirth,
        // Some parrots and tortoises get very old.
        firstDate: DateTime(today.year - 150),
        lastDate: today,
        suggestedDate: today,
        startWithYear: true,
        isOptional: true,
        onChanged: (date) => _dateOfBirth = date,
      ),
      TextFormField(
        controller: _chipNumber,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: _l10n.chipNumber,
          helperText: _l10n.optional,
        ),
        validator: (value) {
          final number = _normalizeChipNumber(value);
          return number == null || _chipNumberPattern.hasMatch(number)
              ? null
              : _l10n.chipNumberInvalid;
        },
      ),
    ];
  }

  @override
  Future<void> save() {
    final details = PetDetails(
      name: _name.text.trim(),
      species: _species!,
      breed: trimToNull(_breed.text),
      dateOfBirth: _dateOfBirth,
      chipNumber: _normalizeChipNumber(_chipNumber.text),
    );
    final pets = ref.read(petsProvider.notifier);

    return switch (widget.pet) {
      final pet? => pets.edit(pet.id, details),
      null => pets.create(details),
    };
  }

  @override
  Future<void> delete() =>
      ref.read(petsProvider.notifier).delete(widget.pet!.id);

  /// The page of the pet makes no sense anymore, so go back to the list.
  @override
  void closeAfterDelete() =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  /// Chip numbers are often printed in groups, e.g. "276 0981 0123 4567".
  static String? _normalizeChipNumber(String? value) =>
      trimToNull(value?.replaceAll(' ', ''));
}
