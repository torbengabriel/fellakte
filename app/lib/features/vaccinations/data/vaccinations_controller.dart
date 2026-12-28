import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reminders/data/reminders_controller.dart';
import '../model/vaccination.dart';
import 'vaccination_repository.dart';

final vaccinationsProvider = AsyncNotifierProvider.autoDispose
    .family<VaccinationsController, List<Vaccination>, String>(
      VaccinationsController.new,
    );

/// The vaccination record of one pet. Reloads after every change.
class VaccinationsController extends AsyncNotifier<List<Vaccination>> {
  VaccinationsController(this.petId);

  final String petId;

  VaccinationRepository get _repository =>
      ref.read(vaccinationRepositoryProvider);

  @override
  Future<List<Vaccination>> build() =>
      ref.watch(vaccinationRepositoryProvider).list(petId);

  Future<void> create(VaccinationDetails details) async {
    await _repository.create(petId, details);
    _reload();
  }

  Future<void> edit(String id, VaccinationDetails details) async {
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
