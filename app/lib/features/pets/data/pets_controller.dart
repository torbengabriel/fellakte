import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    ref.invalidateSelf();
  }

  Future<void> edit(String id, PetDetails details) async {
    await _repository.update(id, details);
    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    ref.invalidateSelf();
  }
}
