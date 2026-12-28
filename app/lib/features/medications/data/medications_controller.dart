import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reminders/data/reminders_controller.dart';
import '../model/medication.dart';
import 'medication_repository.dart';

final medicationsProvider = AsyncNotifierProvider.autoDispose
    .family<MedicationsController, List<Medication>, String>(
      MedicationsController.new,
    );

/// The medication plan of one pet. Reloads after every change.
class MedicationsController extends AsyncNotifier<List<Medication>> {
  MedicationsController(this.petId);

  final String petId;

  MedicationRepository get _repository =>
      ref.read(medicationRepositoryProvider);

  @override
  Future<List<Medication>> build() =>
      ref.watch(medicationRepositoryProvider).list(petId);

  Future<void> create(MedicationDetails details) async {
    await _repository.create(petId, details);
    _reload();
  }

  Future<void> edit(String id, MedicationDetails details) async {
    await _repository.update(petId, id, details);
    _reload();
  }

  Future<void> delete(String id) async {
    await _repository.delete(petId, id);
    _reload();
  }

  void _reload() {
    ref.invalidateSelf();
    ref.invalidate(remindersProvider);
  }
}
