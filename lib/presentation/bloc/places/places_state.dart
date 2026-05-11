import 'package:equatable/equatable.dart';
import 'package:nearnow/domain/entities/place.dart';

sealed class PlacesState extends Equatable {
  const PlacesState();

  @override
  List<Object?> get props => [];
}

class PlacesLoading extends PlacesState {
  const PlacesLoading();
}

class PlacesLoaded extends PlacesState {
  const PlacesLoaded({
    required this.places,
    required this.userLatitude,
    required this.userLongitude,
  });

  final List<Place> places;
  final double userLatitude;
  final double userLongitude;

  @override
  List<Object?> get props => [places, userLatitude, userLongitude];
}

class PlacesOffline extends PlacesState {
  const PlacesOffline({
    required this.places,
    required this.userLatitude,
    required this.userLongitude,
  });

  final List<Place> places;
  final double userLatitude;
  final double userLongitude;

  @override
  List<Object?> get props => [places, userLatitude, userLongitude];
}

class PlacesError extends PlacesState {
  const PlacesError(this.message, {this.permissionDenied = false});

  final String message;
  final bool permissionDenied;

  @override
  List<Object?> get props => [message, permissionDenied];
}
