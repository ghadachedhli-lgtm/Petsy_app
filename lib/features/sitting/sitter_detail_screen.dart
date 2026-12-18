import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/pet_sitter.dart';
import '../../data/models/service_type.dart';
import '../../providers/booking_provider.dart';
import '../../providers/services_provider.dart';

class SitterDetailScreen extends StatelessWidget {
  final String sitterId;

  const SitterDetailScreen({super.key, required this.sitterId});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ServicesProvider>();
    final bp = context.watch<BookingProvider>();
    final sitter = sp.sitterById(sitterId);

    if (sitter == null) {
      return const Scaffold(body: Center(child: Text('Sitter not found.')));
    }

    final liveFeedbacks = bp.feedbacksForProvider(sitter.id);
    final rating = bp.recomputeProviderRating(
      providerId: sitter.id,
      baseRating: sitter.rating,
      baseCount: sitter.reviewCount,
    );
    final allReviews = [
      ...liveFeedbacks.map(
        (f) => SitterReview(
          authorName: 'You',
          rating: f.rating,
          comment: f.comment,
          createdAt: f.createdAt,
        ),
      ),
      ...sitter.reviews,
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Sitter Details',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        actions: [
          IconButton(
            icon: Icon(
              sitter.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: sitter.isFavorite ? AppColors.danger : AppColors.ink,
            ),
            onPressed: () =>
                sp.toggleFavorite(ServiceType.petSitting, sitter.id),
            tooltip: 'Favorite',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.sittingOrange.withValues(
                        alpha: 0.15,
                      ),
                      child: Text(
                        sitter.initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.sittingOrange,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  sitter.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (sitter.isVerified) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified,
                                  size: 18,
                                  color: AppColors.success,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${sitter.area} · ${sitter.distanceKm.toStringAsFixed(1)} km away',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 15,
                                color: Color(0xFFF5A623),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${rating.toStringAsFixed(1)} (${allReviews.length} reviews)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatCurrency(sitter.pricePerDayTnd),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue,
                          ),
                        ),
                        const Text(
                          AppStrings.perDay,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  sitter.bio,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.ink,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Info & availability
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
                _DetailLine(
                  icon: Icons.pets,
                  label: 'Accepted pets',
                  value: sitter.acceptedPets.join(', '),
                ),
                const Divider(height: 22, color: AppColors.line),
                _DetailLine(
                  icon: Icons.calendar_today_outlined,
                  label: 'Availability',
                  value: sitter.availabilitySummary,
                ),
                const Divider(height: 22, color: AppColors.line),
                _DetailLine(
                  icon: Icons.home_outlined,
                  label: 'Services',
                  value: sitter.services.join(' · '),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Reviews
          const Text(
            AppStrings.reviewsTitle,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final rev in allReviews)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        rev.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Color(0xFFF5A623),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${rev.rating}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rev.comment,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamed(AppRoutes.bookSitting, arguments: sitter.id),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text(AppStrings.bookSitting),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
