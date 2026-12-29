import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../model/pet.dart';

final petRepositoryProvider = Provider<PetRepository>(
  (ref) => ApiPetRepository(ref.watch(apiClientProvider)),
);

abstract interface class PetRepository {
  Future<List<Pet>> list();
  Future<void> create(PetDetails details);
  Future<void> update(String id, PetDetails details);
  Future<void> delete(String id);

  /// Where to load the photo from, or null if the pet has none.
  Uri? photoUrl(Pet pet);
  Future<void> changePhoto(String id, Uint8List photo);
  Future<void> removePhoto(String id);
}

class ApiPetRepository implements PetRepository {
  const ApiPetRepository(this._api);

  static const _path = '/api/pets';

  final ApiClient _api;

  @override
  Future<List<Pet>> list() async {
    final json = await _api.get(_path) as List<Object?>;
    return [
      for (final item in json) Pet.fromJson(item! as Map<String, Object?>),
    ];
  }

  @override
  Future<void> create(PetDetails details) => _api.post(_path, details.toJson());

  @override
  Future<void> update(String id, PetDetails details) =>
      _api.put('$_path/$id', details.toJson());

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  @override
  Uri? photoUrl(Pet pet) => switch (pet.photoId) {
    final photoId? => _api.resolve('$_path/${pet.id}/photo/$photoId'),
    null => null,
  };

  @override
  Future<void> changePhoto(String id, Uint8List photo) =>
      _api.putBytes('$_path/$id/photo', photo);

  @override
  Future<void> removePhoto(String id) => _api.delete('$_path/$id/photo');
}
