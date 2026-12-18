enum BookingType { vet, grooming, petSitting }

enum BookingStatus { pending, confirmed, completed, cancelled }

enum SittingLocationType { atSitterHome, atMyHome }

enum FeedbackType { compliment, suggestion, complaint }

class BookingFeedback {
  final int rating;
  final FeedbackType type;
  final String reason;
  final String comment;
  final DateTime createdAt;

  const BookingFeedback({
    required this.rating,
    required this.type,
    required this.reason,
    required this.comment,
    required this.createdAt,
  });

  BookingFeedback copyWith({
    int? rating,
    FeedbackType? type,
    String? reason,
    String? comment,
    DateTime? createdAt,
  }) => BookingFeedback(
    rating: rating ?? this.rating,
    type: type ?? this.type,
    reason: reason ?? this.reason,
    comment: comment ?? this.comment,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'type': type.name,
    'reason': reason,
    'comment': comment,
    'createdAt': createdAt.toIso8601String(),
  };

  factory BookingFeedback.fromJson(Map<String, dynamic> json) =>
      BookingFeedback(
        rating: (json['rating'] as num).toInt(),
        type: FeedbackType.values.byName(json['type'] as String),
        reason: json['reason'] as String,
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class Booking {
  static const double defaultAtHomeFeeTnd = 10;

  final String id; // PC-####
  final BookingType type;
  final String providerId;
  final String providerName;
  final String? providerPhone;
  final String serviceName;
  final String petId;
  final String petName;
  final String petSpecies;
  final String? petAge;
  final String? petNotes;
  final String startDateIso; // YYYY-MM-DD
  final String? endDateIso; // YYYY-MM-DD for pet sitting
  final String timeSlot; // HH:mm or 'Full day'
  final String locationAddress;
  final bool atHome;
  final SittingLocationType? sittingLocation;
  final String? notes;
  final double servicePriceTnd;
  final double extraFeeTnd;
  final int daysCount;
  final double totalTnd;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String paymentMethod; // always 'cash'
  final bool isPaid;
  final BookingFeedback? feedback;

  const Booking({
    required this.id,
    required this.type,
    required this.providerId,
    required this.providerName,
    this.providerPhone,
    required this.serviceName,
    this.petId = '',
    required this.petName,
    required this.petSpecies,
    this.petAge,
    this.petNotes,
    required this.startDateIso,
    this.endDateIso,
    required this.timeSlot,
    required this.locationAddress,
    this.atHome = false,
    this.sittingLocation,
    this.notes,
    required this.servicePriceTnd,
    this.extraFeeTnd = 0,
    this.daysCount = 1,
    required this.totalTnd,
    this.status = BookingStatus.pending,
    required this.createdAt,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
    this.paymentMethod = 'cash',
    this.isPaid = false,
    this.feedback,
  });

  String get petSummary => '$petName · $petSpecies';

  bool get isUpcoming =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  bool get canCancel =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  bool get canLeaveFeedback =>
      status == BookingStatus.completed && feedback == null;

  static double calculateTotal({
    required double servicePriceTnd,
    required bool atHome,
    int days = 1,
    double atHomeFee = defaultAtHomeFeeTnd,
  }) => (servicePriceTnd * days) + (atHome ? atHomeFee : 0);

  Booking copyWith({
    String? id,
    BookingType? type,
    String? providerId,
    String? providerName,
    String? providerPhone,
    String? serviceName,
    String? petId,
    String? petName,
    String? petSpecies,
    String? petAge,
    String? petNotes,
    String? startDateIso,
    String? endDateIso,
    String? timeSlot,
    String? locationAddress,
    bool? atHome,
    SittingLocationType? sittingLocation,
    String? notes,
    double? servicePriceTnd,
    double? extraFeeTnd,
    int? daysCount,
    double? totalTnd,
    BookingStatus? status,
    DateTime? createdAt,
    DateTime? confirmedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? paymentMethod,
    bool? isPaid,
    BookingFeedback? feedback,
  }) => Booking(
    id: id ?? this.id,
    type: type ?? this.type,
    providerId: providerId ?? this.providerId,
    providerName: providerName ?? this.providerName,
    providerPhone: providerPhone ?? this.providerPhone,
    serviceName: serviceName ?? this.serviceName,
    petId: petId ?? this.petId,
    petName: petName ?? this.petName,
    petSpecies: petSpecies ?? this.petSpecies,
    petAge: petAge ?? this.petAge,
    petNotes: petNotes ?? this.petNotes,
    startDateIso: startDateIso ?? this.startDateIso,
    endDateIso: endDateIso ?? this.endDateIso,
    timeSlot: timeSlot ?? this.timeSlot,
    locationAddress: locationAddress ?? this.locationAddress,
    atHome: atHome ?? this.atHome,
    sittingLocation: sittingLocation ?? this.sittingLocation,
    notes: notes ?? this.notes,
    servicePriceTnd: servicePriceTnd ?? this.servicePriceTnd,
    extraFeeTnd: extraFeeTnd ?? this.extraFeeTnd,
    daysCount: daysCount ?? this.daysCount,
    totalTnd: totalTnd ?? this.totalTnd,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    confirmedAt: confirmedAt ?? this.confirmedAt,
    completedAt: completedAt ?? this.completedAt,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    isPaid: isPaid ?? this.isPaid,
    feedback: feedback ?? this.feedback,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'providerId': providerId,
    'providerName': providerName,
    'providerPhone': providerPhone,
    'serviceName': serviceName,
    'petId': petId,
    'petName': petName,
    'petSpecies': petSpecies,
    'petAge': petAge,
    'petNotes': petNotes,
    'startDateIso': startDateIso,
    'endDateIso': endDateIso,
    'timeSlot': timeSlot,
    'locationAddress': locationAddress,
    'atHome': atHome,
    'sittingLocation': sittingLocation?.name,
    'notes': notes,
    'servicePriceTnd': servicePriceTnd,
    'extraFeeTnd': extraFeeTnd,
    'daysCount': daysCount,
    'totalTnd': totalTnd,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'confirmedAt': confirmedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'cancelledAt': cancelledAt?.toIso8601String(),
    'paymentMethod': paymentMethod,
    'isPaid': isPaid,
    'feedback': feedback?.toJson(),
  };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] as String,
    type: BookingType.values.byName(json['type'] as String),
    providerId: json['providerId'] as String,
    providerName: json['providerName'] as String,
    providerPhone: json['providerPhone'] as String?,
    serviceName: json['serviceName'] as String,
    petId: (json['petId'] as String?) ?? '',
    petName: json['petName'] as String,
    petSpecies: json['petSpecies'] as String,
    petAge: json['petAge'] as String?,
    petNotes: json['petNotes'] as String?,
    startDateIso: json['startDateIso'] as String,
    endDateIso: json['endDateIso'] as String?,
    timeSlot: json['timeSlot'] as String,
    locationAddress: json['locationAddress'] as String,
    atHome: (json['atHome'] as bool?) ?? false,
    sittingLocation: json['sittingLocation'] == null
        ? null
        : SittingLocationType.values.byName(json['sittingLocation'] as String),
    notes: json['notes'] as String?,
    servicePriceTnd: (json['servicePriceTnd'] as num).toDouble(),
    extraFeeTnd: (json['extraFeeTnd'] as num?)?.toDouble() ?? 0,
    daysCount: (json['daysCount'] as num?)?.toInt() ?? 1,
    totalTnd: (json['totalTnd'] as num).toDouble(),
    status: BookingStatus.values.byName(json['status'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    confirmedAt: json['confirmedAt'] == null
        ? null
        : DateTime.parse(json['confirmedAt'] as String),
    completedAt: json['completedAt'] == null
        ? null
        : DateTime.parse(json['completedAt'] as String),
    cancelledAt: json['cancelledAt'] == null
        ? null
        : DateTime.parse(json['cancelledAt'] as String),
    paymentMethod: (json['paymentMethod'] as String?) ?? 'cash',
    isPaid: (json['isPaid'] as bool?) ?? false,
    feedback: json['feedback'] == null
        ? null
        : BookingFeedback.fromJson(json['feedback'] as Map<String, dynamic>),
  );
}
