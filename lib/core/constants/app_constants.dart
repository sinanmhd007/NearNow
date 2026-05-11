/// Overpass API (OpenStreetMap) — free public endpoint.
abstract final class AppConstants {
  static const String overpassInterpreterUrl =
      'https://overpass-api.de/api/interpreter';

  /// Public Overpass mirrors (same API) — used if the primary host errors.
  static const List<String> overpassInterpreterFallbackUrls = [
    'https://overpass.kumi.systems/api/interpreter',
    'https://overpass.openstreetmap.ru/api/interpreter',
  ];

  /// Required by overpass-api.de (406 if missing or generic). Must identify
  /// this app — not a stock browser / Dart default UA.
  static const String overpassUserAgent =
      'NearNow/1.0 (Emergency assistance; Flutter; non-commercial; '
      'https://wiki.openstreetmap.org/wiki/Overpass_API)';

  /// Search radius in meters (balance coverage vs. speed).
  static const double defaultSearchRadiusMeters = 12000;

  static const String appName = 'NearNow';
  static const String hivePlacesBox = 'nearnow_places_v1';
  static const String hiveSettingsBox = 'nearnow_settings_v1';
  static const String hiveFavoritesBox = 'nearnow_favorites_v1';
}
