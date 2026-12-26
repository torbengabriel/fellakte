/// Kinds of animals. The names match the values of the API.
enum Species {
  dog('paw'),
  cat('paw'),
  bird('bird'),
  reptile('reptile'),
  horse('hoof'),
  goat('hoof'),
  smallMammal('small_mammal'),
  fish('fish'),
  exotic('exotic'),
  other('paw');

  const Species(this._track);

  final String _track;

  /// Picture of the track this animal leaves.
  String get trackAsset => 'assets/tracks/$_track.svg';

  /// Species that a newer backend may add are shown as [other].
  static Species fromApi(String value) =>
      values.asNameMap()[value] ?? Species.other;
}
