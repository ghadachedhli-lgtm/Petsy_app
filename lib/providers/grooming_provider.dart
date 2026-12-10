import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../core/utils/geo_utils.dart';
import '../core/utils/text_utils.dart';
import '../data/models/grooming_place.dart';
import '../data/repositories/groomer_repository.dart';
import '../data/services/location_service.dart';
import '../data/services/nominatim_service.dart';

enum GroomingStatus { idle, loading, ready, error }

enum GroomingFilter { nearest, openNow, atHome }

class GroomingProvider extends ChangeNotifier {
  final GroomerRepository _repository;
  final LocationService _location;
  final NominatimService _nominatim;

  GroomingProvider(
    this._repository,
    this._location, [
    NominatimService? nominatim,
  ]) : _nominatim = nominatim ?? NominatimService();

  GroomingStatus status = GroomingStatus.idle;
  LatLng? userPosition;
  LatLng? geocodedCenter;
  bool isLocationFallback = false;
  List<GroomingPlace> _allPlaces = [];
  List<GroomingPlace> places = [];
  String searchQuery = '';
  GroomingFilter filter = GroomingFilter.nearest;
  String? error;
  Timer? _debounce;

  Future<void> load({DateTime? now}) async {
    status = GroomingStatus.loading;
    error = null;
    notifyListeners();
    try {
      final loc = await _location.getPositionOrFallback();
      userPosition = loc.center;
      isLocationFallback = loc.isFallback;

      final raw = await _repository.getGroomers();
      _allPlaces = raw
          .map((g) => g.copyWith(
                distanceKm: haversineKm(
                  lat1: loc.center.latitude,
                  lng1: loc.center.longitude,
                  lat2: g.lat,
                  lng2: g.lng,
                ),
              ))
          .toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      _applyFilters(now: now);
      status = GroomingStatus.ready;
    } catch (_) {
      error = 'Unable to load grooming places. Please try again.';
      status = GroomingStatus.error;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      geocodedCenter = null;
      _applyFilters();
      if (places.isEmpty && searchQuery.trim().length >= 3) {
        geocodedCenter = await _nominatim.searchPlace(searchQuery);
      }
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    searchQuery = '';
    geocodedCenter = null;
    _applyFilters();
    notifyListeners();
  }

  void setFilter(GroomingFilter newFilter, {DateTime? now}) {
    filter = newFilter;
    _applyFilters(now: now);
    notifyListeners();
  }

  void toggleFavorite(String placeId) {
    _allPlaces = _allPlaces
        .map((g) =>
            g.id == placeId ? g.copyWith(isFavorite: !g.isFavorite) : g)
        .toList();
    _applyFilters();
    notifyListeners();
  }

  GroomingPlace? byId(String id) {
    for (final g in _allPlaces) {
      if (g.id == id) return g;
    }
    return null;
  }

  void _applyFilters({DateTime? now}) {
    final current = now ?? DateTime.now();
    places = _allPlaces.where((g) {
      final matchesQuery = matchesNormalizedQuery(
        searchQuery,
        [g.name, g.address, g.servicesSummary],
      );
      if (!matchesQuery) return false;
      switch (filter) {
        case GroomingFilter.nearest:
          return true;
        case GroomingFilter.openNow:
          return g.isOpenAt(current);
        case GroomingFilter.atHome:
          return g.supportsAtHome;
      }
    }).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
