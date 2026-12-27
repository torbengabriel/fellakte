import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../model/vaccination.dart';

final vaccinationRepositoryProvider = Provider<VaccinationRepository>(
  (ref) => ApiVaccinationRepository(ref.watch(apiClientProvider)),
);

abstract interface class VaccinationRepository {
  Future<List<Vaccination>> list(String petId);
  Future<void> create(String petId, VaccinationDetails details);
  Future<void> update(String petId, String id, VaccinationDetails details);
  Future<void> delete(String petId, String id);
}

class ApiVaccinationRepository implements VaccinationRepository {
  const ApiVaccinationRepository(this._api);

  final ApiClient _api;

  static String _path(String petId) => '/api/pets/$petId/vaccinations';

  @override
  Future<List<Vaccination>> list(String petId) async {
    final json = await _api.get(_path(petId)) as List<Object?>;
    return [
      for (final item in json)
        Vaccination.fromJson(item! as Map<String, Object?>),
    ];
  }

  @override
  Future<void> create(String petId, VaccinationDetails details) =>
      _api.post(_path(petId), details.toJson());

  @override
  Future<void> update(String petId, String id, VaccinationDetails details) =>
      _api.put('${_path(petId)}/$id', details.toJson());

  @override
  Future<void> delete(String petId, String id) =>
      _api.delete('${_path(petId)}/$id');
}
