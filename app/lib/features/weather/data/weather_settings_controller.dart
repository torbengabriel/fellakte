import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/place.dart';
import '../model/weather_settings.dart';
import 'weather_settings_store.dart';

final weatherSettingsProvider =
    AsyncNotifierProvider<WeatherSettingsController, WeatherSettings>(
      WeatherSettingsController.new,
    );

class WeatherSettingsController extends AsyncNotifier<WeatherSettings> {
  @override
  Future<WeatherSettings> build() =>
      ref.watch(weatherSettingsStoreProvider).load();

  /// Shows the weather at [place].
  Future<void> turnOn(Place place) =>
      _save(WeatherSettings(isEnabled: true, place: place));

  /// Remembers the place for the next time.
  Future<void> turnOff() => _save(WeatherSettings(place: state.value?.place));

  Future<void> _save(WeatherSettings settings) async {
    await ref.read(weatherSettingsStoreProvider).save(settings);
    state = AsyncData(settings);
  }
}
