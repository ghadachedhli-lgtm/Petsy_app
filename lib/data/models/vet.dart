import 'opening_hours.dart';

class Vet {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double lat;
  final double lng;
  final double rating;
  final OpeningHours openingHours;
  final bool is24x7;
  final bool isEmergency;
  final List<String> specialties;
  final String shortDescription;
  final double distanceKm;
  final bool isFavorite;
  final double consultationFeeTnd;

  const Vet({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.openingHours,
    this.is24x7 = false,
    this.isEmergency = false,
    this.specialties = const [],
    this.shortDescription = '',
    this.distanceKm = 0,
    this.isFavorite = false,
    this.consultationFeeTnd = 50,
  });

  bool isOpenAt(DateTime now) => is24x7 || openingHours.isOpenAt(now);

  Vet copyWith({
    String? id,
    String? name,
    String? address,
    String? phone,
    double? lat,
    double? lng,
    double? rating,
    OpeningHours? openingHours,
    bool? is24x7,
    bool? isEmergency,
    List<String>? specialties,
    String? shortDescription,
    double? distanceKm,
    bool? isFavorite,
    double? consultationFeeTnd,
  }) =>
      Vet(
        id: id ?? this.id,
        name: name ?? this.name,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        rating: rating ?? this.rating,
        openingHours: openingHours ?? this.openingHours,
        is24x7: is24x7 ?? this.is24x7,
        isEmergency: isEmergency ?? this.isEmergency,
        specialties: specialties ?? this.specialties,
        shortDescription: shortDescription ?? this.shortDescription,
        distanceKm: distanceKm ?? this.distanceKm,
        isFavorite: isFavorite ?? this.isFavorite,
        consultationFeeTnd: consultationFeeTnd ?? this.consultationFeeTnd,
      );
}
