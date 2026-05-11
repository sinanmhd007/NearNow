import 'dart:io';

import 'package:nearnow/core/utils/distance_utils.dart';
import 'package:nearnow/data/services/cache_service.dart';
import 'package:nearnow/data/services/location_service.dart';
import 'package:nearnow/data/services/overpass_service.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';
import 'package:nearnow/domain/repositories/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl({
    required OverpassService overpassService,
    required LocationService locationService,
    required CacheService cacheService,
  })  : _overpass = overpassService,
        _location = locationService,
        _cache = cacheService;

  final OverpassService _overpass;
  final LocationService _location;
  final CacheService _cache;

  @override
  Future<PlacesFetchResult> fetchNearby(EmergencyCategory category) async {
    try {
      final position = await _location.getCurrentPosition();
      final lat = position.latitude;
      final lon = position.longitude;
      await _cache.saveLastKnownLocation(lat, lon);

      try {
        final rawPlaces = await _overpass.queryNearby(
          category: category,
          latitude: lat,
          longitude: lon,
        );
        final sorted = sortByDistance(rawPlaces, lat, lon);
        final withDistances = _attachDistances(sorted, lat, lon);
        if (withDistances.isNotEmpty) {
          await _cache.savePlacesForCategory(
            categoryKey: category.storageKey,
            userLat: lat,
            userLon: lon,
            places: withDistances,
          );
        }
        return PlacesFetchLoaded(
          places: withDistances,
          userLatitude: lat,
          userLongitude: lon,
        );
      } on SocketException catch (_) {
        return await _offlineFallback(category, lat, lon);
      } on HttpException catch (_) {
        return await _offlineFallback(category, lat, lon);
      } on OverpassException catch (e) {
        final offline = await _offlineFallback(category, lat, lon);
        if (offline is PlacesFetchOffline) return offline;
        return PlacesFetchError(e.message);
      } catch (_) {
        return await _offlineFallback(category, lat, lon);
      }
    } on LocationException catch (e) {
      final lastLoc = await _cache.loadLastKnownLocation();
      final cached = await _cache.loadPlacesForCategory(category.storageKey);
      if (lastLoc != null &&
          cached != null &&
          cached.places.isNotEmpty) {
        final withDistances =
            _attachDistances(cached.places, lastLoc.lat, lastLoc.lon);
        return PlacesFetchOffline(
          places: withDistances,
          userLatitude: lastLoc.lat,
          userLongitude: lastLoc.lon,
        );
      }
      return PlacesFetchError(
        e.message,
        permissionDenied: e.permissionDenied ||
            e.permissionDeniedForever ||
            e.serviceDisabled,
      );
    } catch (e) {
      return PlacesFetchError('Could not read location: $e');
    }
  }

  Future<PlacesFetchResult> _offlineFallback(
    EmergencyCategory category,
    double lat,
    double lon,
  ) async {
    final cached = await _cache.loadPlacesForCategory(category.storageKey);
    if (cached != null && cached.places.isNotEmpty) {
      final withDistances = _attachDistances(cached.places, lat, lon);
      return PlacesFetchOffline(
        places: withDistances,
        userLatitude: lat,
        userLongitude: lon,
      );
    }
    return PlacesFetchError(
      'No connection and no saved results for this category yet.',
    );
  }

  List<Place> _attachDistances(List<Place> places, double lat, double lon) {
    return places
        .map(
          (p) => p.copyWith(
            distanceMeters: distanceMeters(lat, lon, p.latitude, p.longitude),
          ),
        )
        .toList();
  }
}
