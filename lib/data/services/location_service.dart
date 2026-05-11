import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Prompts for permission when still denied (non-blocking warm-up).
  Future<void> warmUpPermission() async {
    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }
  }

  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() =>
      Geolocator.checkPermission();

  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  /// Resolves a usable [Position] without relying on Geolocator's short
  /// built-in [LocationSettings.timeLimit] (which often triggers
  /// [TimeoutException] on emulators or a cold GPS fix).
  Future<Position> getCurrentPosition() async {
    final enabled = await isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationException(
        'Location services are turned off. Enable them in system settings.',
        serviceDisabled: true,
      );
    }

    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Location permission denied. Open app settings to allow access.',
        permissionDeniedForever: true,
      );
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        'Location permission is required to find nearby services.',
        permissionDenied: true,
      );
    }

    final cached = await Geolocator.getLastKnownPosition();

    Future<Position> withTimeout(LocationAccuracy acc, Duration wait) async {
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(accuracy: acc),
        ).timeout(wait);
      } on TimeoutException {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) return last;
        if (cached != null) return cached;
        rethrow;
      }
    }

    try {
      return await withTimeout(LocationAccuracy.medium, const Duration(seconds: 50));
    } on TimeoutException catch (_) {
      try {
        return await withTimeout(LocationAccuracy.low, const Duration(seconds: 35));
      } on TimeoutException catch (_) {
        throw const LocationException(
          'Could not get a location fix. On an emulator, set a mock location '
          '(Android: Extended controls → Location). On a phone: enable GPS, use '
          'High accuracy mode, try near a window, then tap Try again.',
        );
      }
    }
  }
}

class LocationException implements Exception {
  const LocationException(
    this.message, {
    this.permissionDenied = false,
    this.permissionDeniedForever = false,
    this.serviceDisabled = false,
  });

  final String message;
  final bool permissionDenied;
  final bool permissionDeniedForever;
  final bool serviceDisabled;

  @override
  String toString() => message;
}
