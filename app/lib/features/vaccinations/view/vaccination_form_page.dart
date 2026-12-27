import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/calendar.dart';
import '../../../core/text.dart';
import '../../../core/widgets/date_input.dart';
import '../../../core/widgets/record_form_page.dart';
import '../../../core/widgets/single_line_input.dart';
import '../../../l10n/app_localizations.dart';
import '../data/vaccinations_controller.dart';
import '../model/vaccination.dart';

/// Adds a vaccination, or edits [vaccination] if one is given.
class VaccinationFormPage extends ConsumerStatefulWidget {
  const VaccinationFormPage({super.key, required this.petId, this.vaccination});

  final String petId;
  final Vaccination? vaccination;

  static Future<void> open(
    BuildContext context,
    String petId, {
    Vaccination? vaccination,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          VaccinationFormPage(petId: petId, vaccination: vaccination),
    ),
  );

  @override
  ConsumerState<VaccinationFormPage> createState() =>
      _VaccinationFormPageState();
}

class _VaccinationFormPageState extends RecordFormState<VaccinationFormPage> {
  late final _vaccine = TextEditingController(text: _initial?.vaccine);
  late final _veterinarian = TextEditingController(
    text: _initial?.veterinarian,
  );
  late final _batchNumber = TextEditingController(text: _initial?.batchNumber);
  late DateTime _vaccinatedOn =
      _initial?.vaccinatedOn ?? ref.read(todayProvider)();
  late DateTime? _validUntil = _initial?.validUntil;

  VaccinationDetails? get _initial => widget.vaccination?.details;
  AppLocalizations get _l10n => AppLocalizations.of(context);
  VaccinationsController get _controller =>
      ref.read(vaccinationsProvider(widget.petId).notifier);

  @override
  void dispose() {
    _vaccine.dispose();
    _veterinarian.dispose();
    _batchNumber.dispose();
    super.dispose();
  }

  @override
  String get title => canDelete ? _l10n.editVaccination : _l10n.addVaccination;

  @override
  bool get canDelete => widget.vaccination != null;

  @override
  DeleteQuestion get deleteQuestion => (
    title: _l10n.deleteTitle(_initial!.vaccine),
    message: _l10n.deleteMessage,
  );

  @override
  List<Widget> get fields {
    final today = ref.watch(todayProvider)();

    return [
      SingleLineInput(
        controller: _vaccine,
        label: _l10n.vaccine,
        requiredMessage: _l10n.vaccineRequired,
      ),
      DateInput(
        label: _l10n.vaccinatedOn,
        value: _vaccinatedOn,
        firstDate: DateTime(today.year - 50),
        lastDate: today,
        suggestedDate: today,
        onChanged: (date) => setState(() => _vaccinatedOn = date!),
      ),
      DateInput(
        label: _l10n.validUntil,
        value: _validUntil,
        firstDate: addDays(_vaccinatedOn, 1),
        lastDate: DateTime(today.year + 20, 12, 31),
        suggestedDate: DateTime(
          _vaccinatedOn.year + 1,
          _vaccinatedOn.month,
          _vaccinatedOn.day,
        ),
        isOptional: true,
        onChanged: (date) => _validUntil = date,
        validator: (date) => date == null || date.isAfter(_vaccinatedOn)
            ? null
            : _l10n.validUntilInvalid,
      ),
      SingleLineInput(controller: _veterinarian, label: _l10n.veterinarian),
      SingleLineInput(
        controller: _batchNumber,
        label: _l10n.batchNumber,
        maxLength: 50,
        capitalization: TextCapitalization.characters,
      ),
    ];
  }

  @override
  Future<void> save() {
    final details = VaccinationDetails(
      vaccine: _vaccine.text.trim(),
      vaccinatedOn: _vaccinatedOn,
      validUntil: _validUntil,
      veterinarian: trimToNull(_veterinarian.text),
      batchNumber: trimToNull(_batchNumber.text),
    );

    return switch (widget.vaccination) {
      final vaccination? => _controller.edit(vaccination.id, details),
      null => _controller.create(details),
    };
  }

  @override
  Future<void> delete() => _controller.delete(widget.vaccination!.id);
}
