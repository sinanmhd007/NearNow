import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';

/// Result of fetching nearby places (network + optional cache).
sealed class PlacesFetchResult {
  const PlacesFetchResult();
}

class PlacesFetchLoaded extends PlacesFetchResult {
  const PlacesFetchLoaded({
    required this.places,
    required this.userLatitude,
    required this.userLongitude,
  });

  final List<Place> places;
  final double userLatitude;
  final double userLongitude;
}

class PlacesFetchOffline extends PlacesFetchResult {
  const PlacesFetchOffline({
    required this.places,
    required this.userLatitude,
    required this.userLongitude,
  });

  final List<Place> places;
  final double userLatitude;
  final double userLongitude;
}

class PlacesFetchError extends PlacesFetchResult {
  const PlacesFetchError(this.message, {this.permissionDenied = false});

  final String message;
  final bool permissionDenied;
}

abstract class PlacesRepository {
  Future<PlacesFetchResult> fetchNearby(EmergencyCategory category);
}
