enum BookingType { vet, grooming }

enum BookingStatus { upcoming, cancelled }

class Booking {
  static const double defaultAtHomeFeeTnd = 10;

  final String id;
  final BookingType type;
  final String placeId;
  final String placeName;
  final String serviceName;
  final int durationMinutes;
  final String dateIso; // YYYY-MM-DD
  final String timeSlot; // HH:mm
  final String petName;
  final String petSpecies;
  final bool atHome;
  final double servicePriceTnd;
  final double atHomeFeeTnd;
  final double totalTnd;
  final BookingStatus status;

  const Booking({
    required this.id,
    required this.type,
    required this.placeId,
    required this.placeName,
    required this.serviceName,
    required this.durationMinutes,
    required this.dateIso,
    required this.timeSlot,
    required this.petName,
    required this.petSpecies,
    required this.atHome,
    required this.servicePriceTnd,
    required this.atHomeFeeTnd,
    required this.totalTnd,
    this.status = BookingStatus.upcoming,
  });

  static double calculateTotal({
    required double servicePriceTnd,
    required bool atHome,
    double atHomeFee = defaultAtHomeFeeTnd,
  }) =>
      servicePriceTnd + (atHome ? atHomeFee : 0);

  Booking copyWith({
    String? id,
    BookingType? type,
    String? placeId,
    String? placeName,
    String? serviceName,
    int? durationMinutes,
    String? dateIso,
    String? timeSlot,
    String? petName,
    String? petSpecies,
    bool? atHome,
    double? servicePriceTnd,
    double? atHomeFeeTnd,
    double? totalTnd,
    BookingStatus? status,
  }) =>
      Booking(
        id: id ?? this.id,
        type: type ?? this.type,
        placeId: placeId ?? this.placeId,
        placeName: placeName ?? this.placeName,
        serviceName: serviceName ?? this.serviceName,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        dateIso: dateIso ?? this.dateIso,
        timeSlot: timeSlot ?? this.timeSlot,
        petName: petName ?? this.petName,
        petSpecies: petSpecies ?? this.petSpecies,
        atHome: atHome ?? this.atHome,
        servicePriceTnd: servicePriceTnd ?? this.servicePriceTnd,
        atHomeFeeTnd: atHomeFeeTnd ?? this.atHomeFeeTnd,
        totalTnd: totalTnd ?? this.totalTnd,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'placeId': placeId,
        'placeName': placeName,
        'serviceName': serviceName,
        'durationMinutes': durationMinutes,
        'dateIso': dateIso,
        'timeSlot': timeSlot,
        'petName': petName,
        'petSpecies': petSpecies,
        'atHome': atHome,
        'servicePriceTnd': servicePriceTnd,
        'atHomeFeeTnd': atHomeFeeTnd,
        'totalTnd': totalTnd,
        'status': status.name,
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        type: BookingType.values.byName(json['type'] as String),
        placeId: json['placeId'] as String,
        placeName: json['placeName'] as String,
        serviceName: json['serviceName'] as String,
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        dateIso: json['dateIso'] as String,
        timeSlot: json['timeSlot'] as String,
        petName: json['petName'] as String,
        petSpecies: json['petSpecies'] as String,
        atHome: json['atHome'] as bool,
        servicePriceTnd: (json['servicePriceTnd'] as num).toDouble(),
        atHomeFeeTnd: (json['atHomeFeeTnd'] as num).toDouble(),
        totalTnd: (json['totalTnd'] as num).toDouble(),
        status: BookingStatus.values.byName(json['status'] as String),
      );
}
