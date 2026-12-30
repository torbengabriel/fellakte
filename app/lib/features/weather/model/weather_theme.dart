/// The looks of the weather on the home page. The names are stored on the
/// device, so they must not change.
enum WeatherTheme {
  standard,
  panorama,
  timeline,
  compact,
  minimal,
  animated;

  /// A theme that no longer exists becomes [standard].
  static WeatherTheme fromName(Object? name) =>
      values.asNameMap()[name] ?? standard;
}
