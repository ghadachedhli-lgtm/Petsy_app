class GroomingService {
  final String id;
  final String name;
  final int durationMinutes;
  final double priceTnd;
  final bool supportsAtHome;
  final bool supportsSalon;

  const GroomingService({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.priceTnd,
    this.supportsAtHome = true,
    this.supportsSalon = true,
  });

  GroomingService copyWith({
    String? id,
    String? name,
    int? durationMinutes,
    double? priceTnd,
    bool? supportsAtHome,
    bool? supportsSalon,
  }) =>
      GroomingService(
        id: id ?? this.id,
        name: name ?? this.name,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        priceTnd: priceTnd ?? this.priceTnd,
        supportsAtHome: supportsAtHome ?? this.supportsAtHome,
        supportsSalon: supportsSalon ?? this.supportsSalon,
      );
}
