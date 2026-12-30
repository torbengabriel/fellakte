import 'dart:convert';

import 'package:fellakte/core/api_client.dart';
import 'package:fellakte/features/weather/data/weather_repository.dart';
import 'package:fellakte/features/weather/model/weather.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fakes.dart';

void main() {
  late Uri url;

  WeatherRepository repositoryAnswering(Object body) => ApiWeatherRepository(
    ApiClient(
      MockClient((request) async {
        url = request.url;
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }),
      Uri.parse('http://localhost:8080'),
    ),
  );

  test('reads the weather', () async {
    final weather = await repositoryAnswering({
      'temperature': -2,
      'apparentTemperature': -6.4,
      'windSpeed': 12,
      'windDirection': 90,
      'hours': [
        {
          'time': '2026-01-15T15:00:00+00:00',
          'temperature': -1.5,
          'condition': 'cloudy',
          'isDay': true,
        },
      ],
      'days': [
        {
          'date': '2026-01-15',
          'condition': 'snow',
          'maxTemperature': 1,
          'minTemperature': -5.2,
          'precipitation': 3.4,
          'precipitationProbability': null,
          'sunrise': '2026-01-15T07:25:00+00:00',
          'sunset': null,
        },
      ],
      'condition': 'snow',
      'isDay': false,
      'precipitation': [
        {
          'kind': 'snow',
          'startsAt': '2026-01-15T15:00:00+00:00',
          'endsAt': '2026-01-15T17:00:00+00:00',
          'probability': null,
        },
      ],
    }).weatherAt(FakeWeatherRepository.cologne);

    expect(
      url.toString(),
      'http://localhost:8080/api/weather?latitude=50.93&longitude=6.95',
    );
    expect(weather.temperature, -2);
    expect(weather.apparentTemperature, -6.4);
    expect(weather.hours.single.temperature, -1.5);
    expect(weather.today?.date, DateTime(2026, 1, 15));
    expect(weather.today?.sunrise, DateTime.utc(2026, 1, 15, 7, 25).toLocal());
    expect(weather.today?.sunset, isNull);
    expect(weather.condition, WeatherCondition.snow);
    expect(
      weather.precipitation.single.startsAt,
      DateTime.utc(2026, 1, 15, 15).toLocal(),
    );
  });

  test('searches places with special characters', () async {
    final places = await repositoryAnswering([
      FakeWeatherRepository.cologne.toJson(),
    ]).searchPlaces('Köln & Bonn');

    expect(url.queryParameters, {'name': 'Köln & Bonn'});
    expect(places.single.area, 'Nordrhein-Westfalen, Deutschland');
  });
}
