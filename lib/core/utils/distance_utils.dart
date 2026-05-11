import 'dart:math' as math;

import 'package:nearnow/domain/entities/place.dart';

/// Haversine distance between two WGS84 coordinates (meters).
double distanceMeters(double lat1, double lon1, double lat2, double lon2) {
  const earthRadiusM = 6371000.0;
  final dLat = _rad(lat2 - lat1);
  final dLon = _rad(lon2 - lon1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusM * c;
}

double _rad(double deg) => deg * math.pi / 180.0;

/// Sort [places] by ascending distance from [from].
List<Place> sortByDistance(List<Place> places, double fromLat, double fromLon) {
  final copy = List<Place>.from(places);
  copy.sort((a, b) {
    final da = distanceMeters(fromLat, fromLon, a.latitude, a.longitude);
    final db = distanceMeters(fromLat, fromLon, b.latitude, b.longitude);
    return da.compareTo(db);
  });
  return copy;
}

String formatDistanceMeters(double meters) {
  if (meters < 1000) {
    return '${meters.round()} m';
  }
  return '${(meters / 1000).toStringAsFixed(1)} km';
}
