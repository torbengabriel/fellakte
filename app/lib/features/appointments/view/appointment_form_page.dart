import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/calendar.dart';
import '../../../core/text.dart';
import '../../../core/widgets/choice_input.dart';
import '../../../core/widgets/date_input.dart';
import '../../../core/widgets/photo_menu.dart';
import '../../../core/widgets/record_form_page.dart';
import '../../../core/widgets/single_line_input.dart';
import '../../../core/widgets/time_input.dart';
import '../../../l10n/app_localizations.dart';
import '../../pets/data/pets_controller.dart';
import '../../pets/data/photo_picker.dart';
import '../data/appointment_repository.dart';
import '../data/appointments_provider.dart';
import '../model/appointment.dart';
import 'appointment_photos_input.dart';

/// Adds an appointment, or edits [appointment] if one is given.
class AppointmentFormPage extends ConsumerStatefulWidget {
  const AppointmentFormPage({
    super.key,
    this.appointment,
    this.petId,
    this.date,
  });

  final Appointment? appointment;

  /// The pet of a new appointment. If it is null, the user can choose.
  final String? petId;

  /// The suggested day of a new appointment.
  final DateTime? date;

  static Future<void> open(
    BuildContext context, {
    Appointment? appointment,
    String? petId,
    DateTime? date,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AppointmentFormPage(
        appointment: appointment,
        petId: petId,
        date: date,
      ),
    ),
  );

  @override
  ConsumerState<AppointmentFormPage> createState() =>
      _AppointmentFormPageState();
}

class _AppointmentFormPageState extends RecordFormState<AppointmentFormPage> {
  static const _maxNotesLength = 4000;

  /// Large enough to read a printed report.
  static const _maxPhotoSize = 2048.0;

  late final _reason = TextEditingController(text: _initial?.reason);
  late final _veterinarian = TextEditingController(
    text: _initial?.veterinarian,
  );
  late final _notes = TextEditingController(text: _initial?.notes);
  late DateTime _date =
      _initial?.date ?? widget.date ?? ref.read(todayProvider)();
  late String? _time = _initial?.time;
  late String? _petId = widget.petId ?? _onlyPetId;

  /// Set as soon as the backend knows the appointment. If a photo fails after
  /// that, saving again must not create a second appointment.
  late Appointment? _stored = widget.appointment;
  late final _photoIds = [...?widget.appointment?.photoIds];
  final _newPhotos = <Uint8List>[];
  final _removedPhotoIds = <String>[];

  AppointmentDetails? get _initial => widget.appointment?.details;
  AppLocalizations get _l10n => AppLocalizations.of(context);
  AppointmentRepository get _repository =>
      ref.read(appointmentRepositoryProvider);

  String? get _onlyPetId => switch (ref.read(petsProvider).value) {
    [final pet] => pet.id,
    _ => null,
  };

  @override
  void dispose() {
    _reason.dispose();
    _veterinarian.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  String get title => canDelete ? _l10n.editAppointment : _l10n.addAppointment;

  @override
  bool get canDelete => widget.appointment != null;

  @override
  DeleteQuestion get deleteQuestion => (
    title: _l10n.deleteTitle(_initial!.reason),
    message: _l10n.deleteAppointmentMessage,
  );

  @override
  List<Widget> get fields {
    final today = ref.watch(todayProvider)();
    final pets = ref.watch(petsProvider).value ?? const [];

    return [
      if (widget.appointment == null && widget.petId == null)
        ChoiceInput(
          label: _l10n.pet,
          value: _petId,
          options: [for (final pet in pets) pet.id],
          optionLabel: (id) =>
              pets.firstWhere((pet) => pet.id == id).details.name,
          onChanged: (id) => _petId = id,
          requiredMessage: _l10n.petRequired,
        ),
      SingleLineInput(
        controller: _reason,
        label: _l10n.reason,
        capitalization: TextCapitalization.sentences,
        requiredMessage: _l10n.reasonRequired,
      ),
      DateInput(
        label: _l10n.date,
        value: _date,
        firstDate: DateTime(today.year - 50),
        lastDate: DateTime(today.year + 10, 12, 31),
        suggestedDate: today,
        onChanged: (date) => _date = date!,
      ),
      TimeInput(
        label: _l10n.time,
        value: _time,
        onChanged: (time) => setState(() => _time = time),
      ),
      SingleLineInput(controller: _veterinarian, label: _l10n.veterinarian),
      TextFormField(
        controller: _notes,
        minLines: 3,
        maxLines: 10,
        maxLength: _maxNotesLength,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: _l10n.notes,
          alignLabelWithHint: true,
          helperText: _l10n.optional,
          counterText: '',
        ),
      ),
      AppointmentPhotosInput(
        storedUrls: [
          if (_stored case final stored?)
            for (final id in _photoIds) _repository.photoUrl(stored, id),
        ],
        newPhotos: _newPhotos,
        onAdd: _addPhoto,
        onRemoveStored: (i) =>
            setState(() => _removedPhotoIds.add(_photoIds.removeAt(i))),
        onRemoveNew: (i) => setState(() => _newPhotos.removeAt(i)),
      ),
    ];
  }

  Future<void> _addPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    final errorMessage = _l10n.photoFailed;
    final source = switch (await showPhotoMenu(context)) {
      PhotoMenuChoice.takePhoto => PhotoSource.camera,
      PhotoMenuChoice.chooseFromLibrary => PhotoSource.library,
      _ => null,
    };
    if (source == null) {
      return;
    }

    try {
      final photo = await ref
          .read(photoPickerProvider)
          .pick(source, maxSize: _maxPhotoSize);
      if (photo != null && mounted) {
        setState(() => _newPhotos.add(photo));
      }
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  /// Every finished step is remembered, so that saving again after an error
  /// continues where it stopped.
  @override
  Future<void> save() async {
    final repository = _repository;
    final details = AppointmentDetails(
      reason: _reason.text.trim(),
      date: _date,
      time: _time,
      veterinarian: trimToNull(_veterinarian.text),
      notes: trimToNull(_notes.text),
    );

    try {
      final Appointment stored;
      if (_stored case final existing?) {
        await repository.update(existing, details);
        stored = existing;
      } else {
        stored = _stored = await repository.create(_petId!, details);
      }

      while (_removedPhotoIds.isNotEmpty) {
        await repository.deletePhoto(stored, _removedPhotoIds.first);
        _removedPhotoIds.removeAt(0);
      }
      while (_newPhotos.isNotEmpty) {
        _photoIds.add(await repository.addPhoto(stored, _newPhotos.first));
        _newPhotos.removeAt(0);
      }
    } finally {
      ref.invalidate(appointmentsProvider);
    }
  }

  @override
  Future<void> delete() async {
    await _repository.delete(widget.appointment!);
    ref.invalidate(appointmentsProvider);
  }
}
