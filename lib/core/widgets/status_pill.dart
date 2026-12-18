import 'package:flutter/material.dart';

import '../../data/models/booking.dart';
import '../l10n/app_strings.dart';
import '../theme.dart';

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const StatusPill({super.key, required this.label, required this.color});

  factory StatusPill.fromBookingStatus(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return const StatusPill(
          label: AppStrings.statusPending,
          color: AppColors.warning,
        );
      case BookingStatus.confirmed:
        return const StatusPill(
          label: AppStrings.statusConfirmed,
          color: AppColors.success,
        );
      case BookingStatus.completed:
        return const StatusPill(
          label: AppStrings.statusCompleted,
          color: AppColors.blue,
        );
      case BookingStatus.cancelled:
        return const StatusPill(
          label: AppStrings.statusCancelled,
          color: AppColors.danger,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
