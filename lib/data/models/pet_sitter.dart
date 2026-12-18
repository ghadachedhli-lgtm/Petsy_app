class SitterReview {
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const SitterReview({
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  SitterReview copyWith({
    String? authorName,
    int? rating,
    String? comment,
    DateTime? createdAt,
  }) => SitterReview(
    authorName: authorName ?? this.authorName,
    rating: rating ?? this.rating,
    comment: comment ?? this.comment,
    createdAt: createdAt ?? this.createdAt,
  );
}

class PetSitter {
  final String id;
  final String name;
  final String area;
  final String address;
  final String phone;
  final double lat;
  final double lng;
  final String bio;
  final double pricePerDayTnd;
  final double homeVisitFeeTnd;
  final double rating;
  final int reviewCount;
  final List<String> services;
  final List<String> acceptedPets;
  final bool supportsAtMyHome;
  final bool supportsAtSitterHome;
  final bool isVerified;
  final List<String> blockedDateIsos;
  final String availabilitySummary;
  final List<SitterReview> reviews;
  final double distanceKm;
  final bool isFavorite;

  const PetSitter({
    required this.id,
    required this.name,
    required this.area,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.bio,
    required this.pricePerDayTnd,
    this.homeVisitFeeTnd = 10,
    required this.rating,
    required this.reviewCount,
    required this.services,
    required this.acceptedPets,
    required this.supportsAtMyHome,
    required this.supportsAtSitterHome,
    this.isVerified = true,
    this.blockedDateIsos = const [],
    required this.availabilitySummary,
    this.reviews = const [],
    this.distanceKm = 0,
    this.isFavorite = false,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'P';
  }

  PetSitter copyWith({
    String? id,
    String? name,
    String? area,
    String? address,
    String? phone,
    double? lat,
    double? lng,
    String? bio,
    double? pricePerDayTnd,
    double? homeVisitFeeTnd,
    double? rating,
    int? reviewCount,
    List<String>? services,
    List<String>? acceptedPets,
    bool? supportsAtMyHome,
    bool? supportsAtSitterHome,
    bool? isVerified,
    List<String>? blockedDateIsos,
    String? availabilitySummary,
    List<SitterReview>? reviews,
    double? distanceKm,
    bool? isFavorite,
  }) => PetSitter(
    id: id ?? this.id,
    name: name ?? this.name,
    area: area ?? this.area,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    bio: bio ?? this.bio,
    pricePerDayTnd: pricePerDayTnd ?? this.pricePerDayTnd,
    homeVisitFeeTnd: homeVisitFeeTnd ?? this.homeVisitFeeTnd,
    rating: rating ?? this.rating,
    reviewCount: reviewCount ?? this.reviewCount,
    services: services ?? this.services,
    acceptedPets: acceptedPets ?? this.acceptedPets,
    supportsAtMyHome: supportsAtMyHome ?? this.supportsAtMyHome,
    supportsAtSitterHome: supportsAtSitterHome ?? this.supportsAtSitterHome,
    isVerified: isVerified ?? this.isVerified,
    blockedDateIsos: blockedDateIsos ?? this.blockedDateIsos,
    availabilitySummary: availabilitySummary ?? this.availabilitySummary,
    reviews: reviews ?? this.reviews,
    distanceKm: distanceKm ?? this.distanceKm,
    isFavorite: isFavorite ?? this.isFavorite,
  );
}
