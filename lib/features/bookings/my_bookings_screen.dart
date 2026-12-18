import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/service_icon_badge.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/booking.dart';
import '../../providers/booking_provider.dart';
import '../../providers/home_tab_provider.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.watch<BookingProvider>();

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(
                AppStrings.myBookingsTitle,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
            const TabBar(
              labelColor: AppColors.blue,
              unselectedLabelColor: AppColors.inkSecondary,
              indicatorColor: AppColors.blue,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: [
                Tab(text: AppStrings.tabUpcoming),
                Tab(text: AppStrings.tabPast),
                Tab(text: AppStrings.tabCancelled),
              ],
            ),
            Expanded(
              child: bp.loading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      children: [
                        _BookingsList(
                          bookings: bp.upcomingBookings,
                          emptyIcon: Icons.calendar_today_outlined,
                          emptyTitle: AppStrings.noUpcomingBookings,
                          emptySubtitle:
                              'Book a vet, grooming session, or pet sitter.',
                        ),
                        _BookingsList(
                          bookings: bp.pastBookings,
                          emptyIcon: Icons.history_rounded,
                          emptyTitle: AppStrings.noPastBookings,
                          emptySubtitle:
                              'Completed appointments will appear here.',
                        ),
                        _BookingsList(
                          bookings: bp.cancelledBookings,
                          emptyIcon: Icons.event_busy_outlined,
                          emptyTitle: AppStrings.noCancelledBookings,
                          emptySubtitle:
                              'Cancelled appointments will appear here.',
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final List<Booking> bookings;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;

  const _BookingsList({
    required this.bookings,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyStateView(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: AppStrings.exploreServices,
        onAction: () => context.read<HomeTabProvider>().setIndex(1),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        final dateText = formatDateRange(b.startDateIso, b.endDateIso);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.card),
            onTap: () =>
                Navigator.of(context)
                    .pushNamed(AppRoutes.bookingDetail, arguments: b.id),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  ServiceIconBadge(type: b.type, size: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.serviceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${b.petName} · ${b.providerName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$dateText · ${b.timeSlot}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusPill.fromBookingStatus(b.status),
                      const SizedBox(height: 6),
                      Text(
                        formatCurrency(b.totalTnd),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
