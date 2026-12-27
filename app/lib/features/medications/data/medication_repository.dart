import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../model/medication.dart';

final medicationRepositoryProvider = Provider<MedicationRepository>(
  (ref) => ApiMedicationRepository(ref.watch(apiClientProvider)),
);

abstract interface class MedicationRepository {
  Future<List<Medication>> list(String petId);
  Future<void> create(String petId, MedicationDetails details);
  Future<void> update(String petId, String id, MedicationDetails details);
  Future<void> delete(String petId, String id);
}

class ApiMedicationRepository implements MedicationRepository {
  const ApiMedicationRepository(this._api);

  final ApiClient _api;

  static String _path(String petId) => '/api/pets/$petId/medications';

  @override
  Future<List<Medication>> list(String petId) async {
    final json = await _api.get(_path(petId)) as List<Object?>;
    return [
      for (final item in json)
        Medication.fromJson(item! as Map<String, Object?>),
    ];
  }

  @override
  Future<void> create(String petId, MedicationDetails details) =>
      _api.post(_path(petId), details.toJson());

  @override
  Future<void> update(String petId, String id, MedicationDetails details) =>
      _api.put('${_path(petId)}/$id', details.toJson());

  @override
  Future<void> delete(String petId, String id) =>
      _api.delete('${_path(petId)}/$id');
}
