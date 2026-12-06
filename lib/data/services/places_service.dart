import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../models/vet.dart';

class PlacesException implements Exception {
  final String message;
  PlacesException(this.message);
  @override
  String toString() => message;
}

/// Google Places API (New) - Nearby Search, restricted to veterinary clinics.
/// Enable "Places API (New)" in Google Cloud for your key.
class PlacesService {
  static final _uri = Uri.parse('https://places.googleapis.com/v1/places:searchNearby');

  Future<List<Vet>> nearbyVets({
    required double lat,
    required double lng,
    double radiusMeters = 5000,
  }) async {
    if (AppConfig.mapsApiKey.isEmpty) {
      throw PlacesException('Missing MAPS_API_KEY (use --dart-define).');
    }
    final res = await http.post(
      _uri,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': AppConfig.mapsApiKey,
        'X-Goog-FieldMask':
            'places.id,places.displayName,places.formattedAddress,places.location,places.rating,places.currentOpeningHours.openNow',
      },
      body: jsonEncode({
        'includedTypes': ['veterinary_care'],
        'maxResultCount': 20,
        'rankPreference': 'DISTANCE',
        'locationRestriction': {
          'circle': {
            'center': {'latitude': lat, 'longitude': lng},
            'radius': radiusMeters,
          },
        },
      }),
    );
    if (res.statusCode != 200) {
      throw PlacesException('Places API error (${res.statusCode}). Check your key and billing.');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final places = (data['places'] as List<dynamic>?) ?? [];
    final vets = places
        .map((e) => Vet.fromPlacesJson(e as Map<String, dynamic>))
        .map((v) => v.withDistance(Geolocator.distanceBetween(lat, lng, v.lat, v.lng) / 1000))
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return vets;
  }
}
