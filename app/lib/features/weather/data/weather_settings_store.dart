import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/weather_settings.dart';

final weatherSettingsStoreProvider = Provider<WeatherSettingsStore>(
  (ref) => DeviceWeatherSettingsStore(SharedPreferencesAsync()),
);

abstract interface class WeatherSettingsStore {
  Future<WeatherSettings> load();
  Future<void> save(WeatherSettings settings);
}

/// Keeps the settings on this device. They are not stored in the backend.
class DeviceWeatherSettingsStore implements WeatherSettingsStore {
  const DeviceWeatherSettingsStore(this._preferences);

  static const _key = 'weather';

  final SharedPreferencesAsync _preferences;

  @override
  Future<WeatherSettings> load() async {
    final json = await _preferences.getString(_key);
    return json == null
        ? const WeatherSettings()
        : WeatherSettings.fromJson(jsonDecode(json) as Map<String, Object?>);
  }

  @override
  Future<void> save(WeatherSettings settings) =>
      _preferences.setString(_key, jsonEncode(settings.toJson()));
}
