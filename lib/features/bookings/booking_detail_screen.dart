import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/service_icon_badge.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/booking.dart';
import '../../providers/booking_provider.dart';

class BookingDetailScreen extends StatelessWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  Future<void> _confirmCancel(BuildContext context, Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: Text(
          'Are you sure you want to cancel your ${booking.serviceName} booking with ${booking.providerName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Yes, cancel'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<BookingProvider>().cancelBooking(booking.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _callProvider(BuildContext context, String phone) async {
    final uri = Uri.parse('tel:${phone.replaceAll(' ', '')}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Phone: $phone')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bp = context.watch<BookingProvider>();
    final booking = bp.byId(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.bookingDetailTitle)),
        body: const Center(child: Text('Booking not found.')),
      );
    }

    final dateText = formatDateRange(booking.startDateIso, booking.endDateIso);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          AppStrings.bookingDetailTitle,
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        actions: [
          if (kDebugMode && booking.canCancel)
            TextButton(
              onPressed: () => bp.advanceStatus(booking.id),
              child: Text(
                booking.status == BookingStatus.pending
                    ? 'Debug: Confirm'
                    : 'Debug: Complete',
                style: const TextStyle(fontSize: 12, color: AppColors.blue),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                ServiceIconBadge(type: booking.type, size: 54),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${booking.id} · ${booking.providerName}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill.fromBookingStatus(booking.status),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Timeline card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Timeline',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                _TimelineStep(
                  title: 'Requested',
                  subtitle: formatTimestamp(booking.createdAt),
                  done: true,
                ),
                if (booking.status == BookingStatus.cancelled)
                  _TimelineStep(
                    title: 'Cancelled',
                    subtitle: booking.cancelledAt != null
                        ? formatTimestamp(booking.cancelledAt!)
                        : 'Booking was cancelled',
                    done: true,
                    isDanger: true,
                    isLast: true,
                  )
                else ...[
                  _TimelineStep(
                    title: 'Confirmed by provider',
                    subtitle: booking.confirmedAt != null
                        ? formatTimestamp(booking.confirmedAt!)
                        : 'Waiting for provider confirmation',
                    done: booking.confirmedAt != null,
                  ),
                  _TimelineStep(
                    title: 'Service day',
                    subtitle: '$dateText · ${booking.timeSlot}',
                    done: booking.status == BookingStatus.completed,
                  ),
                  _TimelineStep(
                    title: 'Completed',
                    subtitle: booking.completedAt != null
                        ? formatTimestamp(booking.completedAt!)
                        : 'Pending service completion',
                    done: booking.status == BookingStatus.completed,
                    isLast: true,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Details card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                _DetailRow('Provider', booking.providerName),
                const Divider(height: 20, color: AppColors.line),
                _DetailRow(
                  'Pet',
                  booking.petAge == null
                      ? booking.petSummary
                      : '${booking.petSummary} (${booking.petAge})',
                ),
                if (booking.petNotes != null &&
                    booking.petNotes!.isNotEmpty) ...[
                  const Divider(height: 20, color: AppColors.line),
                  _DetailRow('Pet notes', booking.petNotes!),
                ],
                const Divider(height: 20, color: AppColors.line),
                _DetailRow('Address', booking.locationAddress),
                const Divider(height: 20, color: AppColors.line),
                _DetailRow('Dates', '$dateText · ${booking.timeSlot}'),
                if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                  const Divider(height: 20, color: AppColors.line),
                  _DetailRow('Notes', booking.notes!),
                ],
                const Divider(height: 20, color: AppColors.line),
                _DetailRow(
                  'Total',
                  formatCurrency(booking.totalTnd),
                  boldBlue: true,
                ),
                const Divider(height: 20, color: AppColors.line),
                Row(
                  children: [
                    const Text(
                      'Payment',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const Spacer(),
                    booking.status == BookingStatus.completed
                        ? const StatusPill(
                            label: AppStrings.paidInCashBadge,
                            color: AppColors.success,
                          )
                        : const StatusPill(
                            label: AppStrings.payCashBadge,
                            color: AppColors.inkSecondary,
                          ),
                  ],
                ),
              ],
            ),
          ),

          if (booking.providerPhone != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _callProvider(context, booking.providerPhone!),
                icon: const Icon(Icons.phone_outlined, size: 18),
                label: const Text(AppStrings.contactProvider),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.line),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),

          // Status-specific actions
          if (booking.canCancel)
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () => _confirmCancel(context, booking),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger, width: 1.5),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text(AppStrings.cancelBooking),
              ),
            )
          else if (booking.canLeaveFeedback)
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pushNamed(AppRoutes.feedback, arguments: booking.id),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text(AppStrings.leaveFeedback),
              ),
            )
          else if (booking.status == BookingStatus.completed &&
              booking.feedback != null)
            _SubmittedFeedbackCard(feedback: booking.feedback!)
          else if (booking.status == BookingStatus.cancelled)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                booking.cancelledAt != null
                    ? 'Cancelled on ${formatTimestamp(booking.cancelledAt!)}.'
                    : 'This booking was cancelled.',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool done;
  final bool isDanger;
  final bool isLast;

  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.done,
    this.isDanger = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDanger
        ? AppColors.danger
        : (done ? AppColors.success : AppColors.inkSecondary);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              done
                  ? (isDanger ? Icons.cancel : Icons.check_circle)
                  : Icons.access_time,
              size: 20,
              color: color,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 24,
                color: done ? color.withValues(alpha: 0.4) : AppColors.line,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.ink : AppColors.inkSecondary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool boldBlue;

  const _DetailRow(this.label, this.value, {this.boldBlue = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: boldBlue ? 16 : 13,
              fontWeight: boldBlue ? FontWeight.w800 : FontWeight.w700,
              color: boldBlue ? AppColors.blue : AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _SubmittedFeedbackCard extends StatelessWidget {
  final BookingFeedback feedback;

  const _SubmittedFeedbackCard({required this.feedback});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.skyLight.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.sky),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Your feedback',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= feedback.rating ? Icons.star : Icons.star_border,
                  size: 16,
                  color: const Color(0xFFF5A623),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${feedback.type.name[0].toUpperCase()}${feedback.type.name.substring(1)} · ${feedback.reason}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.blue,
            ),
          ),
          const SizedBox(height: 4),
          Text(feedback.comment, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
