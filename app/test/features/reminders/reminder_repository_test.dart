import 'dart:convert';

import 'package:fellakte/core/api_client.dart';
import 'package:fellakte/features/medications/model/dosage.dart';
import 'package:fellakte/features/reminders/data/reminder_repository.dart';
import 'package:fellakte/features/reminders/model/daily_reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final requests = <http.Request>[];

  ReminderRepository repositoryAnswering(int status, [Object? body]) {
    requests.clear();
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(body == null ? '' : jsonEncode(body), status);
    });
    return ApiReminderRepository(
      ApiClient(client, Uri.parse('http://localhost:8080')),
    );
  }

  DoseReminder dose({String? time}) => DoseReminder(
    petId: 'p',
    petName: 'Peppy',
    medicationId: 'm',
    name: 'Beispielmittel',
    form: DosageForm.tablet,
    doseAmount: 0.25,
    doseUnit: DoseUnit.piece,
    time: time,
  );

  test('reads the reminders of today', () async {
    final reminders = await repositoryAnswering(200, {
      'date': '2026-06-15',
      'medications': [
        {
          'petId': 'p',
          'petName': 'Peppy',
          'medicationId': 'm',
          'name': 'Beispielmittel',
          'form': 'tablet',
          'doseAmount': 0.250,
          'doseUnit': 'piece',
          'time': '08:00',
          'givenAt': '2026-06-15T06:03:00+00:00',
        },
      ],
      'vaccinations': [
        {
          'petId': 'p',
          'petName': 'Peppy',
          'vaccinationId': 'v',
          'vaccine': 'Tollwut',
          'validUntil': '2026-06-01',
          'isExpired': true,
        },
      ],
    }).today();

    expect(reminders.date, DateTime(2026, 6, 15));
    expect(reminders.doses.single.doseAmount, 0.25);
    expect(
      reminders.doses.single.givenAt,
      DateTime.utc(2026, 6, 15, 6, 3).toLocal(),
    );
    expect(reminders.vaccinations.single.isExpired, isTrue);
  });

  test('marks a dose as given and open again', () async {
    final date = DateTime(2026, 6, 5);
    final repository = repositoryAnswering(204);

    await repository.markAsGiven(dose(time: '08:00'), date);
    await repository.markAsOpen(dose(), date);

    expect(requests.map((request) => '${request.method} ${request.url}'), [
      'PUT http://localhost:8080/api/pets/p/medications/m/intakes/2026-06-05?time=08:00',
      'DELETE http://localhost:8080/api/pets/p/medications/m/intakes/2026-06-05',
    ]);
  });
}
