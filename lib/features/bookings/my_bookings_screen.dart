import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../data/models/booking.dart';
import '../../providers/booking_provider.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          AppStrings.myBookingsTitle,
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
      ),
      body: bp.loading
          ? const Center(child: CircularProgressIndicator())
          : bp.bookings.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 48, color: AppColors.inkSecondary),
                      SizedBox(height: 12),
                      Text(
                        AppStrings.noBookingsYet,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: bp.bookings.length,
                  itemBuilder: (context, index) {
                    final b = bp.bookings[index];
                    final isUpcoming = b.status == BookingStatus.upcoming;
                    final statusColor = isUpcoming ? AppColors.blue : AppColors.inkSecondary;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  b.placeName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isUpcoming
                                      ? AppStrings.statusUpcoming
                                      : AppStrings.statusCancelled,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${b.serviceName} · ${b.durationMinutes} min',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${b.dateIso} at ${b.timeSlot} · ${b.petName} (${b.petSpecies})',
                            style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                          ),
                          if (b.atHome) ...[
                            const SizedBox(height: 4),
                            const Text(
                              AppStrings.atHomeService,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blue,
                              ),
                            ),
                          ],
                          const Divider(height: 20, color: AppColors.line),
                          Row(
                            children: [
                              Text(
                                '${b.totalTnd.toStringAsFixed(0)} ${AppStrings.currency} · Cash',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.blue,
                                ),
                              ),
                              const Spacer(),
                              if (isUpcoming)
                                TextButton(
                                  onPressed: () => bp.cancelBooking(b.id),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                  ),
                                  child: const Text(AppStrings.cancelBooking),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
