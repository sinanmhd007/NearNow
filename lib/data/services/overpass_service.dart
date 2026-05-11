import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nearnow/core/constants/app_constants.dart';
import 'package:nearnow/data/models/osm_tags.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';

class OverpassService {
  OverpassService({http.Client? httpClient}) : _client = httpClient ?? http.Client();

  final http.Client _client;

  Future<List<Place>> queryNearby({
    required EmergencyCategory category,
    required double latitude,
    required double longitude,
    double radiusMeters = AppConstants.defaultSearchRadiusMeters,
  }) async {
    final amenity = category.amenity;
    final r = radiusMeters.round();
    final lat = latitude;
    final lon = longitude;

    final query = '''
[out:json][timeout:35];
(
  node["amenity"="$amenity"](around:$r,$lat,$lon);
  way["amenity"="$amenity"](around:$r,$lat,$lon);
);
out center tags 40;
''';

    final urls = <String>[
      AppConstants.overpassInterpreterUrl,
      ...AppConstants.overpassInterpreterFallbackUrls,
    ];

    http.Response? response;
    Object? lastError;
    for (final base in urls) {
      try {
        response = await _client
            .post(
              Uri.parse(base),
              headers: {
                'Content-Type': 'text/plain; charset=utf-8',
                'Accept': '*/*',
                'User-Agent': AppConstants.overpassUserAgent,
              },
              body: query,
            )
            .timeout(const Duration(seconds: 55));
        if (response.statusCode == 200) break;
        if (response.statusCode == 429 || response.statusCode == 504) {
          lastError = OverpassException(
            'Overpass is busy (HTTP ${response.statusCode}). '
            'Wait a minute and try again.',
          );
          continue;
        }
        lastError = OverpassException(
          'Overpass returned HTTP ${response.statusCode}. Try again shortly.',
        );
        response = null;
      } catch (e) {
        lastError = e;
        response = null;
      }
    }

    if (response == null || response.statusCode != 200) {
      if (lastError is OverpassException) throw lastError;
      throw OverpassException(
        lastError?.toString() ?? 'Could not reach Overpass. Check your connection.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const OverpassException('Unexpected Overpass response shape.');
    }

    final elements = decoded['elements'];
    if (elements is! List) {
      return const [];
    }

    final places = <Place>[];
    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final place = _parseElement(raw);
      if (place != null) places.add(place);
    }
    return places;
  }

  Place? _parseElement(Map<String, dynamic> el) {
    final id = el['id'];
    if (id is! int) return null;

    double? lat;
    double? lon;
    final type = el['type'] as String?;
    if (type == 'node') {
      lat = (el['lat'] as num?)?.toDouble();
      lon = (el['lon'] as num?)?.toDouble();
    } else {
      final center = el['center'];
      if (center is Map<String, dynamic>) {
        lat = (center['lat'] as num?)?.toDouble();
        lon = (center['lon'] as num?)?.toDouble();
      }
    }
    if (lat == null || lon == null) return null;

    final tags = Map<String, dynamic>.from(el['tags'] as Map? ?? {});
    final name = _pickName(tags);
    final address = _formatAddress(tags);
    final phone = _pickPhone(tags);

    return Place(
      osmId: id,
      name: name,
      latitude: lat,
      longitude: lon,
      address: address,
      phone: phone,
    );
  }

  String _pickName(Map<String, dynamic> tags) {
    final direct = tags[OsmTags.name]?.toString().trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final op = tags[OsmTags.operatorTag]?.toString().trim();
    if (op != null && op.isNotEmpty) return op;
    final brand = tags[OsmTags.brand]?.toString().trim();
    if (brand != null && brand.isNotEmpty) return brand;
    return 'Unnamed place';
  }

  String? _formatAddress(Map<String, dynamic> tags) {
    final parts = <String>[];
    final housenumber = tags[OsmTags.addrHousenumber]?.toString().trim();
    final street = tags[OsmTags.addrStreet]?.toString().trim();
    if (street != null && street.isNotEmpty) {
      parts.add(
        [
          if (housenumber != null && housenumber.isNotEmpty) housenumber,
          street,
        ].join(' '),
      );
    }
    final suburb = tags[OsmTags.addrSuburb]?.toString().trim();
    final city = tags[OsmTags.addrCity]?.toString().trim();
    final place = tags[OsmTags.addrPlace]?.toString().trim();
    final locality = city ?? place ?? suburb;
    if (locality != null && locality.isNotEmpty) parts.add(locality);
    final postcode = tags[OsmTags.addrPostcode]?.toString().trim();
    if (postcode != null && postcode.isNotEmpty) parts.add(postcode);
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  String? _pickPhone(Map<String, dynamic> tags) {
    final raw = tags[OsmTags.phone] ??
        tags[OsmTags.contactPhone] ??
        tags[OsmTags.contactMobile] ??
        tags[OsmTags.phoneMobile];
    if (raw == null) return null;
    final s = raw.toString();
    if (s.trim().isEmpty) return null;
    final first = s.split(';').map((e) => e.trim()).firstWhere(
          (e) => e.isNotEmpty,
          orElse: () => '',
        );
    return first.isEmpty ? null : first;
  }

  void dispose() {
    _client.close();
  }
}

class OverpassException implements Exception {
  const OverpassException(this.message);
  final String message;

  @override
  String toString() => message;
}
