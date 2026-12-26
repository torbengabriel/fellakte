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
}
