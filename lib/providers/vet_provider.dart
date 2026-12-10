import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../core/utils/geo_utils.dart';
import '../core/utils/text_utils.dart';
import '../data/models/vet.dart';
import '../data/repositories/vet_repository.dart';
import '../data/services/location_service.dart';
import '../data/services/nominatim_service.dart';

enum VetStatus { idle, loading, ready, error }

enum VetFilter { nearest, openNow, is247 }

class VetProvider extends ChangeNotifier {
  final VetRepository _repository;
  final LocationService _location;
  final NominatimService _nominatim;

  VetProvider(
    this._repository,
    this._location, [
    NominatimService? nominatim,
  ]) : _nominatim = nominatim ?? NominatimService();

  VetStatus status = VetStatus.idle;
  LatLng? userPosition;
  LatLng? geocodedCenter;
  bool isLocationFallback = false;
  List<Vet> _allVets = [];
  List<Vet> vets = [];
  String searchQuery = '';
  VetFilter filter = VetFilter.nearest;
  String? error;
  Timer? _debounce;

  /// Gets the user position (falling back to La Marsa if denied) and loads vets.
  Future<void> load({DateTime? now}) async {
    status = VetStatus.loading;
    error = null;
    notifyListeners();
    try {
      final loc = await _location.getPositionOrFallback();
      userPosition = loc.center;
      isLocationFallback = loc.isFallback;

      final raw = await _repository.getVets();
      _allVets = raw
          .map((v) => v.copyWith(
                distanceKm: haversineKm(
                  lat1: loc.center.latitude,
                  lng1: loc.center.longitude,
                  lat2: v.lat,
                  lng2: v.lng,
                ),
              ))
          .toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      _applyFilters(now: now);
      status = VetStatus.ready;
    } catch (_) {
      error = 'Unable to load nearby vets. Please try again.';
      status = VetStatus.error;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      geocodedCenter = null;
      _applyFilters();
      if (vets.isEmpty && searchQuery.trim().length >= 3) {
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

  void setFilter(VetFilter newFilter, {DateTime? now}) {
    filter = newFilter;
    _applyFilters(now: now);
    notifyListeners();
  }

  void toggleFavorite(String vetId) {
    _allVets = _allVets
        .map((v) => v.id == vetId ? v.copyWith(isFavorite: !v.isFavorite) : v)
        .toList();
    _applyFilters();
    notifyListeners();
  }

  Vet? byId(String id) {
    for (final v in _allVets) {
      if (v.id == id) return v;
    }
    return null;
  }

  void _applyFilters({DateTime? now}) {
    vets = filterAndSortVets(
      all: _allVets,
      query: searchQuery,
      filter: filter,
      now: now ?? DateTime.now(),
    );
  }

  static List<Vet> filterAndSortVets({
    required List<Vet> all,
    required String query,
    required VetFilter filter,
    required DateTime now,
  }) {
    final filtered = all.where((v) {
      final matchesQuery = matchesNormalizedQuery(
        query,
        [v.name, v.address, ...v.specialties],
      );
      if (!matchesQuery) return false;
      switch (filter) {
        case VetFilter.nearest:
          return true;
        case VetFilter.openNow:
          return v.isOpenAt(now);
        case VetFilter.is247:
          return v.is24x7;
      }
    }).toList();

    filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return filtered;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
