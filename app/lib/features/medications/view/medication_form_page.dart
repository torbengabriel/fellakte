import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/calendar.dart';
import '../../../core/widgets/choice_input.dart';
import '../../../core/widgets/date_input.dart';
import '../../../core/widgets/record_form_page.dart';
import '../../../core/widgets/single_line_input.dart';
import '../../../l10n/app_localizations.dart';
import '../data/medications_controller.dart';
import '../model/dosage.dart';
import '../model/dose_amount.dart';
import '../model/medication.dart';
import 'medication_labels.dart';

/// Adds a medication, or edits [medication] if one is given.
class MedicationFormPage extends ConsumerStatefulWidget {
  const MedicationFormPage({super.key, required this.petId, this.medication});

  final String petId;
  final Medication? medication;

  static Future<void> open(
    BuildContext context,
    String petId, {
    Medication? medication,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MedicationFormPage(petId: petId, medication: medication),
    ),
  );

  @override
  ConsumerState<MedicationFormPage> createState() => _MedicationFormPageState();
}

class _MedicationFormPageState extends RecordFormState<MedicationFormPage> {
  static const _maxIntervalDays = 365;
  static const _commonIntervals = [1, 2, 3];

  /// Stands for "every x days" among the interval options.
  static const _customInterval = 0;

  late final _name = TextEditingController(text: _initial?.name);
  late final _doseAmount = TextEditingController(
    text: switch (_initial) {
      final initial? => DoseAmount.format(
        initial.doseAmount,
        asFraction: initial.doseUnit == DoseUnit.piece,
      ),
      null => null,
    },
  );
  late final _customDays = TextEditingController(
    text: _initial?.intervalDays.toString(),
  );
  late DosageForm _form = _initial?.form ?? DosageForm.tablet;
  late DoseUnit _doseUnit = _initial?.doseUnit ?? _form.usualUnit;
  late int _interval = switch (_initial?.intervalDays) {
    null => 1,
    final days when _commonIntervals.contains(days) => days,
    _ => _customInterval,
  };
  late List<String> _times = _initial?.times ?? const [];
  late DateTime _startsOn = _initial?.startsOn ?? ref.read(todayProvider)();
  late DateTime? _endsOn = _initial?.endsOn;

  MedicationDetails? get _initial => widget.medication?.details;
  AppLocalizations get _l10n => AppLocalizations.of(context);
  MedicationsController get _controller =>
      ref.read(medicationsProvider(widget.petId).notifier);

  @override
  void dispose() {
    _name.dispose();
    _doseAmount.dispose();
    _customDays.dispose();
    super.dispose();
  }

  @override
  String get title => canDelete ? _l10n.editMedication : _l10n.addMedication;

  @override
  bool get canDelete => widget.medication != null;

  @override
  DeleteQuestion get deleteQuestion =>
      (title: _l10n.deleteTitle(_initial!.name), message: _l10n.deleteMessage);

  @override
  List<Widget> get fields {
    final today = ref.watch(todayProvider)();

    return [
      SingleLineInput(
        controller: _name,
        label: _l10n.medicationName,
        requiredMessage: _l10n.nameRequired,
      ),
      DropdownButtonFormField(
        initialValue: _form,
        decoration: InputDecoration(labelText: _l10n.dosageForm),
        items: [
          for (final form in DosageForm.values)
            DropdownMenuItem(
              value: form,
              child: Text(_l10n.dosageFormLabel(form)),
            ),
        ],
        onChanged: (form) => setState(() {
          _form = form!;
          _doseUnit = form.usualUnit;
        }),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: TextFormField(
              controller: _doseAmount,
              // Shows digits together with "/" and "," on the iPhone.
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: _l10n.doseAmount,
                helperText: _l10n.doseAmountHint,
                errorMaxLines: 3,
              ),
              validator: (value) => DoseAmount.parse(value ?? '') == null
                  ? _l10n.doseAmountInvalid
                  : null,
            ),
          ),
          Expanded(
            child: DropdownButtonFormField(
              // Shows the new unit when the form changes it.
              key: ValueKey(_doseUnit),
              initialValue: _doseUnit,
              isExpanded: true,
              decoration: InputDecoration(labelText: _l10n.doseUnit),
              items: [
                for (final unit in DoseUnit.values)
                  DropdownMenuItem(
                    value: unit,
                    child: Text(_l10n.doseUnitLabel(unit)),
                  ),
              ],
              onChanged: (unit) => setState(() => _doseUnit = unit!),
            ),
          ),
        ],
      ),
      ChoiceInput(
        label: _l10n.interval,
        value: _interval,
        options: const [..._commonIntervals, _customInterval],
        optionLabel: (days) => days == _customInterval
            ? _l10n.customInterval
            : _l10n.intervalLabel(days),
        onChanged: (days) => setState(() => _interval = days),
      ),
      if (_interval == _customInterval)
        TextFormField(
          controller: _customDays,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: _l10n.customIntervalDays),
          validator: (value) => switch (int.tryParse(value ?? '')) {
            final days? when days >= 1 && days <= _maxIntervalDays => null,
            _ => _l10n.customIntervalInvalid(_maxIntervalDays),
          },
        ),
      _TimesInput(
        times: _times,
        onChanged: (times) => setState(() => _times = times),
      ),
      DateInput(
        label: _l10n.startsOn,
        value: _startsOn,
        firstDate: DateTime(today.year - 20),
        lastDate: DateTime(today.year + 2, 12, 31),
        suggestedDate: today,
        onChanged: (date) => setState(() => _startsOn = date!),
      ),
      DateInput(
        label: _l10n.endsOn,
        value: _endsOn,
        firstDate: _startsOn,
        lastDate: DateTime(today.year + 20, 12, 31),
        suggestedDate: today,
        isOptional: true,
        onChanged: (date) => _endsOn = date,
        validator: (date) => date == null || !date.isBefore(_startsOn)
            ? null
            : _l10n.endsOnInvalid,
      ),
    ];
  }

  @override
  Future<void> save() {
    final details = MedicationDetails(
      name: _name.text.trim(),
      form: _form,
      doseAmount: DoseAmount.parse(_doseAmount.text)!,
      doseUnit: _doseUnit,
      intervalDays: _interval == _customInterval
          ? int.parse(_customDays.text)
          : _interval,
      times: _times,
      startsOn: _startsOn,
      endsOn: _endsOn,
    );

    return switch (widget.medication) {
      final medication? => _controller.edit(medication.id, details),
      null => _controller.create(details),
    };
  }

  @override
  Future<void> delete() => _controller.delete(widget.medication!.id);
}

class _TimesInput extends StatelessWidget {
  const _TimesInput({required this.times, required this.onChanged});

  final List<String> times;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        InputLabel(l10n.times),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final time in times)
              InputChip(
                label: Text(time),
                deleteButtonTooltipMessage: l10n.clear,
                onDeleted: () => onChanged([
                  for (final other in times)
                    if (other != time) other,
                ]),
              ),
            ActionChip(
              avatar: const Icon(Icons.add),
              label: Text(l10n.addTime),
              onPressed: () => _add(context),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _add(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      final time =
          '${picked.hour.toString().padLeft(2, '0')}:'
          '${picked.minute.toString().padLeft(2, '0')}';
      onChanged({...times, time}.toList()..sort());
    }
  }
}
