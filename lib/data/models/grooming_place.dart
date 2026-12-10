import 'grooming_service.dart';
import 'opening_hours.dart';

class GroomingPlace {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double lat;
  final double lng;
  final double rating;
  final OpeningHours openingHours;
  final bool supportsAtHome;
  final String servicesSummary;
  final List<GroomingService> services;
  final double distanceKm;
  final bool isFavorite;

  const GroomingPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.openingHours,
    required this.supportsAtHome,
    required this.servicesSummary,
    required this.services,
    this.distanceKm = 0,
    this.isFavorite = false,
  });

  bool isOpenAt(DateTime now) => openingHours.isOpenAt(now);

  GroomingPlace copyWith({
    String? id,
    String? name,
    String? address,
    String? phone,
    double? lat,
    double? lng,
    double? rating,
    OpeningHours? openingHours,
    bool? supportsAtHome,
    String? servicesSummary,
    List<GroomingService>? services,
    double? distanceKm,
    bool? isFavorite,
  }) =>
      GroomingPlace(
        id: id ?? this.id,
        name: name ?? this.name,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        rating: rating ?? this.rating,
        openingHours: openingHours ?? this.openingHours,
        supportsAtHome: supportsAtHome ?? this.supportsAtHome,
        servicesSummary: servicesSummary ?? this.servicesSummary,
        services: services ?? this.services,
        distanceKm: distanceKm ?? this.distanceKm,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}
