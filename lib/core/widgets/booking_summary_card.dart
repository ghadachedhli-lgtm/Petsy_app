import 'package:flutter/material.dart';

import '../../data/models/booking.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'service_icon_badge.dart';

class BookingSummaryCard extends StatelessWidget {
  final BookingType type;
  final String title;
  final String subtitle;
  final double priceTnd;
  final String? priceSuffix;

  const BookingSummaryCard({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.priceTnd,
    this.priceSuffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ServiceIconBadge(type: type, size: 48, isCircle: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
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
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatCurrency(priceTnd),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              if (priceSuffix != null)
                Text(
                  priceSuffix!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
