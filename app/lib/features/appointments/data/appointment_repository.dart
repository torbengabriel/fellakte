import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../model/appointment.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => ApiAppointmentRepository(ref.watch(apiClientProvider)),
);

abstract interface class AppointmentRepository {
  /// The appointments of all pets, in the order of time.
  Future<List<Appointment>> list();
  Future<Appointment> create(String petId, AppointmentDetails details);
  Future<void> update(Appointment appointment, AppointmentDetails details);
  Future<void> delete(Appointment appointment);

  Uri photoUrl(Appointment appointment, String photoId);

  /// Returns the id of the new photo.
  Future<String> addPhoto(Appointment appointment, Uint8List photo);
  Future<void> deletePhoto(Appointment appointment, String photoId);
}

class ApiAppointmentRepository implements AppointmentRepository {
  const ApiAppointmentRepository(this._api);

  final ApiClient _api;

  static String _path(Appointment appointment) =>
      '/api/pets/${appointment.petId}/appointments/${appointment.id}';

  @override
  Future<List<Appointment>> list() async {
    final json = await _api.get('/api/appointments') as List<Object?>;
    return [
      for (final item in json)
        Appointment.fromJson(item! as Map<String, Object?>),
    ];
  }

  @override
  Future<Appointment> create(String petId, AppointmentDetails details) async =>
      Appointment.fromJson(
        await _api.post('/api/pets/$petId/appointments', details.toJson())
            as Map<String, Object?>,
      );

  @override
  Future<void> update(Appointment appointment, AppointmentDetails details) =>
      _api.put(_path(appointment), details.toJson());

  @override
  Future<void> delete(Appointment appointment) =>
      _api.delete(_path(appointment));

  @override
  Uri photoUrl(Appointment appointment, String photoId) =>
      _api.resolve('${_path(appointment)}/photos/$photoId');

  @override
  Future<String> addPhoto(Appointment appointment, Uint8List photo) async {
    final json = await _api.postBytes(
      '${_path(appointment)}/photos',
      photo,
    ) as Map<String, Object?>;
    return json['id']! as String;
  }

  @override
  Future<void> deletePhoto(Appointment appointment, String photoId) =>
      _api.delete('${_path(appointment)}/photos/$photoId');
}
