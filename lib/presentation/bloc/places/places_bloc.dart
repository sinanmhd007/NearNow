import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/domain/repositories/places_repository.dart';
import 'package:nearnow/presentation/bloc/places/places_event.dart';
import 'package:nearnow/presentation/bloc/places/places_state.dart';

class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  PlacesBloc({required PlacesRepository repository})
      : _repository = repository,
        super(const PlacesLoading()) {
    on<PlacesRequested>(_onRequested);
  }

  final PlacesRepository _repository;

  Future<void> _onRequested(
    PlacesRequested event,
    Emitter<PlacesState> emit,
  ) async {
    emit(const PlacesLoading());
    final result = await _repository.fetchNearby(event.category);
    switch (result) {
      case PlacesFetchLoaded(:final places, :final userLatitude, :final userLongitude):
        emit(
          PlacesLoaded(
            places: places,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
          ),
        );
      case PlacesFetchOffline(:final places, :final userLatitude, :final userLongitude):
        emit(
          PlacesOffline(
            places: places,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
          ),
        );
      case PlacesFetchError(:final message, :final permissionDenied):
        emit(PlacesError(message, permissionDenied: permissionDenied));
    }
  }
}
