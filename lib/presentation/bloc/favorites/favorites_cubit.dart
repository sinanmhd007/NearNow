import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/data/services/favorites_storage.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';

class FavoritesCubit extends Cubit<List<FavoriteEntry>> {
  FavoritesCubit(this._storage) : super(const []) {
    _load();
  }

  final FavoritesStorage _storage;

  Future<void> _load() async {
    emit(await _storage.loadAll());
  }

  Future<void> refresh() => _load();

  bool isFavorite(EmergencyCategory category, Place place) {
    final id = _id(category, place);
    return state.any((e) => e.id == id);
  }

  Future<void> toggle(EmergencyCategory category, Place place) async {
    final id = _id(category, place);
    final next = List<FavoriteEntry>.from(state);
    final idx = next.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      next.removeAt(idx);
    } else {
      next.add(FavoriteEntry(category: category, place: place));
    }
    await _storage.saveAll(next);
    emit(next);
  }

  String _id(EmergencyCategory category, Place place) =>
      '${category.storageKey}_${place.osmId}';
}
