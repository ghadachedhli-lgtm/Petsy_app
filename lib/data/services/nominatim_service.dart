import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Optional OSM Nominatim geocoding service.
/// Enforces a valid User-Agent and max 1 request/second per OSM usage policy.
class NominatimService {
  final bool enabled;
  final http.Client _client;
  DateTime? _lastRequestAt;

  NominatimService({this.enabled = true, http.Client? client})
    : _client = client ?? http.Client();

  Future<LatLng?> searchPlace(String query) async {
    if (!enabled) return null;
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    final now = DateTime.now();
    if (_lastRequestAt != null) {
      final elapsed = now.difference(_lastRequestAt!);
      if (elapsed < const Duration(seconds: 1)) {
        await Future<void>.delayed(const Duration(seconds: 1) - elapsed);
      }
    }
    _lastRequestAt = DateTime.now();

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': '$trimmed, Tunisia',
        'format': 'json',
        'limit': '1',
      });
      final res = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': 'PetsyApp/1.0 (com.example.petsy_app)',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode != 200) return null;
      final list = jsonDecode(res.body) as List<dynamic>;
      if (list.isEmpty) return null;
      final first = list.first as Map<String, dynamic>;
      final lat = double.tryParse(first['lat'] as String? ?? '');
      final lon = double.tryParse(first['lon'] as String? ?? '');
      if (lat == null || lon == null) return null;
      return LatLng(lat, lon);
    } catch (_) {
      return null;
    }
  }
}
