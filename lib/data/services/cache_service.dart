import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:nearnow/core/constants/app_constants.dart';
import 'package:nearnow/domain/entities/place.dart';

/// Hive-backed cache for last results and last known coordinates.
class CacheService {
  CacheService(this._box);

  final Box<String> _box;

  static Future<CacheService> open() async {
    final box = await Hive.openBox<String>(AppConstants.hivePlacesBox);
    return CacheService(box);
  }

  String _placesKey(String categoryKey) => 'places_$categoryKey';
  String _metaKey(String categoryKey) => 'meta_$categoryKey';

  Future<void> savePlacesForCategory({
    required String categoryKey,
    required double userLat,
    required double userLon,
    required List<Place> places,
  }) async {
    final payload = jsonEncode({
      'userLat': userLat,
      'userLon': userLon,
      'savedAt': DateTime.now().toIso8601String(),
      'places': places.map((e) => e.toJson()).toList(),
    });
    await _box.put(_placesKey(categoryKey), payload);
    await _box.put(
      _metaKey(categoryKey),
      jsonEncode({'userLat': userLat, 'userLon': userLon}),
    );
  }

  Future<CachedPlaces?> loadPlacesForCategory(String categoryKey) async {
    final raw = _box.get(_placesKey(categoryKey));
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final userLat = (map['userLat'] as num).toDouble();
      final userLon = (map['userLon'] as num).toDouble();
      final savedAt = DateTime.tryParse(map['savedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final list = (map['places'] as List<dynamic>)
          .map((e) => Place.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return CachedPlaces(
        userLat: userLat,
        userLon: userLon,
        savedAt: savedAt,
        places: list,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastKnownLocation(double lat, double lon) async {
    await _box.put(
      'last_loc',
      jsonEncode({'lat': lat, 'lon': lon, 'at': DateTime.now().toIso8601String()}),
    );
  }

  Future<({double lat, double lon})?> loadLastKnownLocation() async {
    final raw = _box.get('last_loc');
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return (
        lat: (m['lat'] as num).toDouble(),
        lon: (m['lon'] as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }
}

class CachedPlaces {
  CachedPlaces({
    required this.userLat,
    required this.userLon,
    required this.savedAt,
    required this.places,
  });

  final double userLat;
  final double userLon;
  final DateTime savedAt;
  final List<Place> places;
}
