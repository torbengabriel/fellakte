import 'dart:convert';
import 'dart:typed_data';

import 'package:fellakte/core/api_client.dart';
import 'package:fellakte/features/appointments/data/appointment_repository.dart';
import 'package:fellakte/features/appointments/model/appointment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late http.Request request;

  AppointmentRepository repositoryAnswering(Object body) =>
      ApiAppointmentRepository(
        ApiClient(
          MockClient((received) async {
            request = received;
            return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
          }),
          Uri.parse('http://localhost:8080'),
        ),
      );

  final details = AppointmentDetails(
    reason: 'Kontrolle',
    date: DateTime(2026, 6, 20),
    time: '10:30',
    veterinarian: 'Dr. Sommer',
    notes: 'Nüchtern kommen',
  );

  test('creates an appointment and returns it', () async {
    final created = await repositoryAnswering({
      'id': 'a',
      'petId': 'p',
      ...details.toJson(),
      'photoIds': <String>[],
    }).create('p', details);

    expect(request.url.path, '/api/pets/p/appointments');
    expect(jsonDecode(request.body), {
      'reason': 'Kontrolle',
      'date': '2026-06-20',
      'time': '10:30',
      'veterinarian': 'Dr. Sommer',
      'notes': 'Nüchtern kommen',
    });
    expect(created.id, 'a');
    expect(created.details.toJson(), details.toJson());
  });

  test('uploads a photo and returns its id', () async {
    final appointment = Appointment(id: 'a', petId: 'p', details: details);
    final repository = repositoryAnswering({'id': 'x'});

    expect(
      await repository.addPhoto(appointment, Uint8List.fromList([1, 2])),
      'x',
    );
    expect(request.method, 'POST');
    expect(request.url.path, '/api/pets/p/appointments/a/photos');
    expect(request.bodyBytes, [1, 2]);
    expect(
      repository.photoUrl(appointment, 'x').path,
      '/api/pets/p/appointments/a/photos/x',
    );
  });
}
