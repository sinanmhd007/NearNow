import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:nearnow/core/constants/app_constants.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';

class FavoritesStorage {
  FavoritesStorage(this._box);

  final Box<String> _box;

  static Future<FavoritesStorage> open() async {
    final box = await Hive.openBox<String>(AppConstants.hiveFavoritesBox);
    return FavoritesStorage(box);
  }

  static const _key = 'items';

  Future<List<FavoriteEntry>> loadAll() async {
    final raw = _box.get(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => FavoriteEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAll(List<FavoriteEntry> items) async {
    await _box.put(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }
}

class FavoriteEntry {
  FavoriteEntry({
    required this.category,
    required this.place,
  });

  final EmergencyCategory category;
  final Place place;

  String get id => '${category.storageKey}_${place.osmId}';

  Map<String, dynamic> toJson() => {
        'category': category.name,
        'place': place.toJson(),
      };

  factory FavoriteEntry.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String;
    final category = EmergencyCategory.values.firstWhere(
      (c) => c.name == catName,
      orElse: () => EmergencyCategory.hospital,
    );
    return FavoriteEntry(
      category: category,
      place: Place.fromJson(Map<String, dynamic>.from(json['place'] as Map)),
    );
  }
}
