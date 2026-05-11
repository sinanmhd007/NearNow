import 'package:equatable/equatable.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';

sealed class PlacesEvent extends Equatable {
  const PlacesEvent();

  @override
  List<Object?> get props => [];
}

class PlacesRequested extends PlacesEvent {
  const PlacesRequested(this.category);

  final EmergencyCategory category;

  @override
  List<Object?> get props => [category];
}
