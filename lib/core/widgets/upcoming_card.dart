import 'package:flutter/material.dart';

import '../../data/models/booking.dart';
import '../l10n/app_strings.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'service_icon_badge.dart';
import 'status_pill.dart';

class UpcomingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;

  const UpcomingCard({super.key, required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateText = formatDateRange(booking.startDateIso, booking.endDateIso);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ServiceIconBadge(type: booking.type, size: 46, isCircle: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${booking.petSummary} · $dateText · ${booking.timeSlot}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill.fromBookingStatus(booking.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class UpcomingEmptyCard extends StatelessWidget {
  final VoidCallback onExplore;

  const UpcomingEmptyCard({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.skyLight,
            child: Icon(
              Icons.calendar_today_outlined,
              color: AppColors.blue,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.noUpcomingBooking,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 2),
                InkWell(
                  onTap: onExplore,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      AppStrings.exploreServices,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
