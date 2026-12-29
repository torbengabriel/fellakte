import 'dart:convert';
import 'dart:typed_data';

import 'package:fellakte/core/api_client.dart';
import 'package:fellakte/features/pets/data/pet_repository.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/pets/model/species.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late http.Request request;

  PetRepository repositoryAnswering(int status, [Object? body]) {
    final client = MockClient((received) async {
      request = received;
      return http.Response.bytes(
        body == null ? const [] : utf8.encode(jsonEncode(body)),
        status,
      );
    });
    return ApiPetRepository(
      ApiClient(client, Uri.parse('http://localhost:8080')),
    );
  }

  test('list reads pets', () async {
    final pets = await repositoryAnswering(200, [
      {
        'id': '1',
        'name': 'Ömer',
        'species': 'smallMammal',
        'breed': 'Zwergkaninchen',
        'dateOfBirth': '2024-02-29',
        'chipNumber': '276098101234567',
      },
      {
        'id': '2',
        'name': 'Klara',
        'species': 'unicorn',
        'breed': null,
        'dateOfBirth': null,
        'chipNumber': null,
      },
    ]).list();

    final [first, second] = pets;
    expect(first.id, '1');
    expect(first.details.name, 'Ömer');
    expect(first.details.species, Species.smallMammal);
    expect(first.details.breed, 'Zwergkaninchen');
    expect(first.details.dateOfBirth, DateTime(2024, 2, 29));
    expect(first.details.chipNumber, '276098101234567');
    expect(second.details.species, Species.other);
    expect(second.details.dateOfBirth, isNull);
  });

  test('update sends all details', () async {
    await repositoryAnswering(200, {}).update(
      '1',
      PetDetails(
        name: 'Peppy',
        species: Species.dog,
        dateOfBirth: DateTime(2021, 5, 4),
      ),
    );

    expect(request.method, 'PUT');
    expect(request.url.toString(), 'http://localhost:8080/api/pets/1');
    expect(request.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(request.body), {
      'name': 'Peppy',
      'species': 'dog',
      'breed': null,
      'dateOfBirth': '2021-05-04',
      'chipNumber': null,
    });
  });

  test('photos have an address of their own', () async {
    final repository = repositoryAnswering(200, {});
    await repository.changePhoto('1', Uint8List.fromList([1, 2]));

    expect(request.method, 'PUT');
    expect(request.url.path, '/api/pets/1/photo');
    expect(request.bodyBytes, [1, 2]);
    const details = PetDetails(name: 'Peppy', species: Species.dog);
    expect(
      repository
          .photoUrl(const Pet(id: '1', details: details, photoId: 'a'))
          .toString(),
      'http://localhost:8080/api/pets/1/photo/a',
    );
    expect(repository.photoUrl(const Pet(id: '1', details: details)), isNull);
  });

  test('delete accepts an empty answer', () async {
    await repositoryAnswering(204).delete('1');

    expect(request.method, 'DELETE');
  });

  test('errors of the server are thrown', () {
    expect(
      repositoryAnswering(500).list(),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
      ),
    );
  });
}
