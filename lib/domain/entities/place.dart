import 'package:equatable/equatable.dart';

/// Domain model for a nearby POI.
class Place extends Equatable {
  const Place({
    required this.osmId,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.phone,
    this.distanceMeters,
  });

  final int osmId;
  final String name;
  final double latitude;
  final double longitude;
  final String? address;
  final String? phone;
  final double? distanceMeters;

  Place copyWith({
    int? osmId,
    String? name,
    double? latitude,
    double? longitude,
    String? address,
    String? phone,
    double? distanceMeters,
  }) {
    return Place(
      osmId: osmId ?? this.osmId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      distanceMeters: distanceMeters ?? this.distanceMeters,
    );
  }

  Map<String, dynamic> toJson() => {
        'osmId': osmId,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'phone': phone,
        'distanceMeters': distanceMeters,
      };

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      osmId: json['osmId'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props =>
      [osmId, name, latitude, longitude, address, phone, distanceMeters];
}
