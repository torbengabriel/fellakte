import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../model/place.dart';
import '../model/weather.dart';
import 'weather_settings_controller.dart';

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => ApiWeatherRepository(ref.watch(apiClientProvider)),
);

/// The weather at the chosen place, or null if it is turned off.
final weatherProvider = FutureProvider<Weather?>((ref) async {
  final settings = await ref.watch(weatherSettingsProvider.future);
  return switch (settings.activePlace) {
    final place? => ref.watch(weatherRepositoryProvider).weatherAt(place),
    null => null,
  };
});

abstract interface class WeatherRepository {
  Future<Weather> weatherAt(Place place);
  Future<List<Place>> searchPlaces(String name);
}

class ApiWeatherRepository implements WeatherRepository {
  const ApiWeatherRepository(this._api);

  static const _path = '/api/weather';

  final ApiClient _api;

  @override
  Future<Weather> weatherAt(Place place) async => Weather.fromJson(
    await _api.get(
      '$_path?latitude=${place.latitude}&longitude=${place.longitude}',
    ) as Map<String, Object?>,
  );

  @override
  Future<List<Place>> searchPlaces(String name) async {
    final query = Uri.encodeQueryComponent(name);
    final json = await _api.get('$_path/places?name=$query') as List<Object?>;
    return [
      for (final item in json) Place.fromJson(item! as Map<String, Object?>),
    ];
  }
}
