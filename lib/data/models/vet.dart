class Vet {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final double? rating;
  final bool? openNow;
  final double distanceKm;

  const Vet({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.rating,
    this.openNow,
    this.distanceKm = 0,
  });

  /// Parses one element of the Places API (New) `places` array.
  factory Vet.fromPlacesJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map<String, dynamic>;
    return Vet(
      id: json['id'] as String,
      name: (json['displayName']?['text'] as String?) ?? 'Veterinary clinic',
      address: (json['formattedAddress'] as String?) ?? '',
      lat: (loc['latitude'] as num).toDouble(),
      lng: (loc['longitude'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      openNow: json['currentOpeningHours']?['openNow'] as bool?,
    );
  }

  Vet withDistance(double km) => Vet(
        id: id,
        name: name,
        address: address,
        lat: lat,
        lng: lng,
        rating: rating,
        openNow: openNow,
        distanceKm: km,
      );
}
