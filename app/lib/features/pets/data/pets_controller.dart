import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appointments/data/appointments_provider.dart';
import '../../reminders/data/reminders_controller.dart';
import '../model/pet.dart';
import 'pet_repository.dart';

final petsProvider = AsyncNotifierProvider<PetsController, List<Pet>>(
  PetsController.new,
);

/// The list of pets. Reloads after every change.
class PetsController extends AsyncNotifier<List<Pet>> {
  PetRepository get _repository => ref.read(petRepositoryProvider);

  @override
  Future<List<Pet>> build() => ref.watch(petRepositoryProvider).list();

  Future<void> create(PetDetails details) async {
    await _repository.create(details);
    _reload();
  }

  Future<void> edit(String id, PetDetails details) async {
    await _repository.update(id, details);
    _reload();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    ref.invalidate(appointmentsProvider);
    _reload();
  }

  Future<void> changePhoto(String id, Uint8List photo) async {
    await _repository.changePhoto(id, photo);
    ref.invalidateSelf();
  }

  Future<void> removePhoto(String id) async {
    await _repository.removePhoto(id);
    ref.invalidateSelf();
  }

  void _reload() {
    ref.invalidateSelf();
    ref.invalidate(remindersProvider);
  }
}
