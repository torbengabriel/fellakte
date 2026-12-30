import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/place.dart';
import '../model/weather_settings.dart';
import '../model/weather_theme.dart';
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
      _save(_current.copyWith(isEnabled: true, place: place));

  /// Remembers the place for the next time.
  Future<void> turnOff() => _save(_current.copyWith(isEnabled: false));

  Future<void> changeTheme(WeatherTheme theme) =>
      _save(_current.copyWith(theme: theme));

  WeatherSettings get _current => state.value ?? const WeatherSettings();

  Future<void> _save(WeatherSettings settings) async {
    await ref.read(weatherSettingsStoreProvider).save(settings);
    state = AsyncData(settings);
  }
}
