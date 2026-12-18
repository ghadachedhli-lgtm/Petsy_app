import 'package:flutter/material.dart';

import '../../data/models/booking.dart';
import '../theme.dart';

class ServiceIconBadge extends StatelessWidget {
  final BookingType type;
  final double size;
  final bool isCircle;

  const ServiceIconBadge({
    super.key,
    required this.type,
    this.size = 48,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    switch (type) {
      case BookingType.vet:
        color = AppColors.vetBlue;
        icon = Icons.local_hospital_rounded;
      case BookingType.grooming:
        color = AppColors.groomingGreen;
        icon = Icons.content_cut_rounded;
      case BookingType.petSitting:
        color = AppColors.sittingOrange;
        icon = Icons.home_rounded;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.48),
    );
  }
}
