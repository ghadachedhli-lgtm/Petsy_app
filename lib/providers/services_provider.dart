import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../core/utils/geo_utils.dart';
import '../core/utils/text_utils.dart';
import '../data/models/grooming_place.dart';
import '../data/models/pet_sitter.dart';
import '../data/models/service_type.dart';
import '../data/models/vet.dart';
import '../data/repositories/groomer_repository.dart';
import '../data/repositories/sitter_repository.dart';
import '../data/repositories/vet_repository.dart';
import '../data/services/location_service.dart';
import '../data/services/nominatim_service.dart';

/// Unified item model used by ServicesMapScreen and ResultsSheet.
class ServicePlaceItem {
  final String id;
  final ServiceType serviceType;
  final String name;
  final String subtitle;
  final double lat;
  final double lng;
  final double distanceKm;
  final double rating;
  final int baseReviewCount;
  final String? primaryTag;
  final bool primaryTagIsBlue;
  final bool isOpenNow;
  final String? secondaryTag;
  final double? pricePerDayTnd;
  final bool hasEmergencyBadge;
  final bool isVerified;

  const ServicePlaceItem({
    required this.id,
    required this.serviceType,
    required this.name,
    required this.subtitle,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    required this.rating,
    required this.baseReviewCount,
    this.primaryTag,
    this.primaryTagIsBlue = false,
    this.isOpenNow = false,
    this.secondaryTag,
    this.pricePerDayTnd,
    this.hasEmergencyBadge = false,
    this.isVerified = false,
  });
}

class ServicesProvider extends ChangeNotifier {
  final VetRepository _vetRepo;
  final GroomerRepository _groomerRepo;
  final SitterRepository _sitterRepo;
  final LocationService _location;
  final NominatimService _nominatim;

  ServicesProvider(
    this._vetRepo,
    this._groomerRepo,
    this._sitterRepo,
    this._location, [
    NominatimService? nominatim,
  ]) : _nominatim = nominatim ?? NominatimService();

  ServiceType? selectedService;
  ServiceFilter filter = ServiceFilter.nearest;
  String searchQuery = '';

  LatLng? userPosition;
  LatLng? geocodedCenter;
  bool isLocationFallback = false;
  bool loadingLocation = false;
  bool loadingPlaces = false;
  String? error;
  String? selectedItemId;

  List<Vet> _vets = [];
  List<GroomingPlace> _groomers = [];
  List<PetSitter> _sitters = [];
  List<ServicePlaceItem> visibleItems = [];

  Timer? _debounce;

  Future<void> ensureLocation() async {
    if (userPosition != null || loadingLocation) return;
    loadingLocation = true;
    notifyListeners();
    final loc = await _location.getPositionOrFallback();
    userPosition = loc.center;
    isLocationFallback = loc.isFallback;
    loadingLocation = false;
    notifyListeners();
  }

  Future<void> selectService(ServiceType? service, {DateTime? now}) async {
    _debounce?.cancel();
    selectedService = service;
    filter = ServiceFilter.nearest;
    searchQuery = '';
    geocodedCenter = null;
    selectedItemId = null;
    error = null;

    if (service == null) {
      visibleItems = [];
      loadingPlaces = false;
      notifyListeners();
      return;
    }

    loadingPlaces = true;
    visibleItems = [];
    notifyListeners();

    try {
      await ensureLocation();
      final center = userPosition ?? LocationService.defaultCenter;

      switch (service) {
        case ServiceType.vet:
          if (_vets.isEmpty) {
            final raw = await _vetRepo.getVets();
            _vets = raw
                .map(
                  (v) => v.copyWith(
                    distanceKm: haversineKm(
                      lat1: center.latitude,
                      lng1: center.longitude,
                      lat2: v.lat,
                      lng2: v.lng,
                    ),
                  ),
                )
                .toList();
          }
        case ServiceType.grooming:
          if (_groomers.isEmpty) {
            final raw = await _groomerRepo.getGroomers();
            _groomers = raw
                .map(
                  (g) => g.copyWith(
                    distanceKm: haversineKm(
                      lat1: center.latitude,
                      lng1: center.longitude,
                      lat2: g.lat,
                      lng2: g.lng,
                    ),
                  ),
                )
                .toList();
          }
        case ServiceType.petSitting:
          if (_sitters.isEmpty) {
            final raw = await _sitterRepo.getSitters();
            _sitters = raw
                .map(
                  (s) => s.copyWith(
                    distanceKm: haversineKm(
                      lat1: center.latitude,
                      lng1: center.longitude,
                      lat2: s.lat,
                      lng2: s.lng,
                    ),
                  ),
                )
                .toList();
          }
      }

      _rebuildVisibleItems(now: now);
      loadingPlaces = false;
    } catch (_) {
      error = 'Unable to load places. Please try again.';
      loadingPlaces = false;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    _debounce?.cancel();
    if (selectedService == null) return;
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      geocodedCenter = null;
      _rebuildVisibleItems();
      if (visibleItems.isEmpty && searchQuery.trim().length >= 3) {
        geocodedCenter = await _nominatim.searchPlace(searchQuery);
      }
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    searchQuery = '';
    geocodedCenter = null;
    _rebuildVisibleItems();
    notifyListeners();
  }

  void setFilter(ServiceFilter newFilter, {DateTime? now}) {
    filter = newFilter;
    _rebuildVisibleItems(now: now);
    notifyListeners();
  }

  void selectItem(String? id) {
    selectedItemId = id;
    notifyListeners();
  }

  void toggleFavorite(ServiceType type, String id) {
    switch (type) {
      case ServiceType.vet:
        _vets = _vets
            .map((v) => v.id == id ? v.copyWith(isFavorite: !v.isFavorite) : v)
            .toList();
      case ServiceType.grooming:
        _groomers = _groomers
            .map((g) => g.id == id ? g.copyWith(isFavorite: !g.isFavorite) : g)
            .toList();
      case ServiceType.petSitting:
        _sitters = _sitters
            .map((s) => s.id == id ? s.copyWith(isFavorite: !s.isFavorite) : s)
            .toList();
    }
    notifyListeners();
  }

  Vet? vetById(String id) {
    for (final v in _vets) {
      if (v.id == id) return v;
    }
    return null;
  }

  GroomingPlace? groomerById(String id) {
    for (final g in _groomers) {
      if (g.id == id) return g;
    }
    return null;
  }

  PetSitter? sitterById(String id) {
    for (final s in _sitters) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Approximate sitter coordinates (slight deterministic offset for privacy).
  static LatLng approximateSitterCoords(PetSitter s) {
    final hash = s.id.codeUnits.fold<int>(0, (a, b) => a + b);
    final dLat = ((hash % 5) - 2) * 0.0007;
    final dLng = (((hash >> 1) % 5) - 2) * 0.0007;
    return LatLng(s.lat + dLat, s.lng + dLng);
  }

  void _rebuildVisibleItems({DateTime? now}) {
    final service = selectedService;
    if (service == null) {
      visibleItems = [];
      return;
    }
    final current = now ?? DateTime.now();

    switch (service) {
      case ServiceType.vet:
        final list = _vets.where((v) {
          if (!matchesNormalizedQuery(searchQuery, [
            v.name,
            v.address,
            ...v.specialties,
          ])) {
            return false;
          }
          if (filter == ServiceFilter.openNow) return v.isOpenAt(current);
          if (filter == ServiceFilter.is247) return v.is24x7;
          return true;
        }).toList()..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

        visibleItems = list.map((v) {
          final open = v.isOpenAt(current);
          return ServicePlaceItem(
            id: v.id,
            serviceType: ServiceType.vet,
            name: v.name,
            subtitle: v.shortDescription,
            lat: v.lat,
            lng: v.lng,
            distanceKm: v.distanceKm,
            rating: v.rating,
            baseReviewCount: 3,
            primaryTag: v.is24x7 ? '24/7' : (open ? 'Open' : 'Closed'),
            primaryTagIsBlue: v.is24x7,
            isOpenNow: open,
            hasEmergencyBadge: v.isEmergency || v.is24x7,
          );
        }).toList();

      case ServiceType.grooming:
        final list = _groomers.where((g) {
          if (!matchesNormalizedQuery(searchQuery, [
            g.name,
            g.address,
            g.servicesSummary,
          ])) {
            return false;
          }
          if (filter == ServiceFilter.openNow) return g.isOpenAt(current);
          if (filter == ServiceFilter.atHome) return g.supportsAtHome;
          return true;
        }).toList()..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

        visibleItems = list.map((g) {
          final open = g.isOpenAt(current);
          return ServicePlaceItem(
            id: g.id,
            serviceType: ServiceType.grooming,
            name: g.name,
            subtitle: g.servicesSummary,
            lat: g.lat,
            lng: g.lng,
            distanceKm: g.distanceKm,
            rating: g.rating,
            baseReviewCount: 3,
            primaryTag: open ? 'Open' : 'Closed',
            isOpenNow: open,
            secondaryTag: g.supportsAtHome ? 'At home' : null,
          );
        }).toList();

      case ServiceType.petSitting:
        final mappedFilter = switch (filter) {
          ServiceFilter.topRated => SitterFilter.topRated,
          ServiceFilter.atMyHome => SitterFilter.atMyHome,
          ServiceFilter.atSitterHome => SitterFilter.atSitterHome,
          _ => SitterFilter.nearest,
        };
        final list = _sitterRepo.filterAndSort(
          all: _sitters,
          query: searchQuery,
          filter: mappedFilter,
        );

        visibleItems = list.map((s) {
          final approx = approximateSitterCoords(s);
          return ServicePlaceItem(
            id: s.id,
            serviceType: ServiceType.petSitting,
            name: s.name,
            subtitle: '${s.area} · ${s.acceptedPets.join(', ')}',
            lat: approx.latitude,
            lng: approx.longitude,
            distanceKm: s.distanceKm,
            rating: s.rating,
            baseReviewCount: s.reviewCount,
            pricePerDayTnd: s.pricePerDayTnd,
            isVerified: s.isVerified,
            secondaryTag: s.supportsAtMyHome ? 'At my home' : null,
          );
        }).toList();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
