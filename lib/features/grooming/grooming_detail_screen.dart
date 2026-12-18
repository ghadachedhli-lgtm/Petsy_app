import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../data/models/booking.dart';
import '../../data/models/grooming_place.dart';
import '../../data/models/grooming_service.dart';
import '../../data/models/service_type.dart';
import '../../providers/booking_provider.dart';
import '../../providers/services_provider.dart';
import '../bookings/booking_screen.dart';

class GroomingDetailScreen extends StatelessWidget {
  final String placeId;

  const GroomingDetailScreen({super.key, required this.placeId});

  Future<void> _openDirections(
    BuildContext context,
    GroomingPlace place,
  ) async {
    final geoUri = Uri.parse(
      'geo:${place.lat},${place.lng}?q=${place.lat},${place.lng}(${Uri.encodeComponent(place.name)})',
    );
    final webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.lat},${place.lng}',
    );
    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ServicesProvider>();
    final bp = context.watch<BookingProvider>();
    final place = sp.groomerById(placeId);
    if (place == null) {
      return const Scaffold(
        body: Center(child: Text('Grooming place not found.')),
      );
    }
    final isOpenNow = place.isOpenAt(DateTime.now());
    final rating = bp.recomputeProviderRating(
      providerId: place.id,
      baseRating: place.rating,
      baseCount: 3,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Grooming Details',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        actions: [
          IconButton(
            icon: Icon(
              place.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: place.isFavorite ? AppColors.danger : AppColors.ink,
            ),
            onPressed: () => sp.toggleFavorite(ServiceType.grooming, place.id),
            tooltip: 'Favorite',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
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
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.groomingGreen.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.content_cut,
                        size: 28,
                        color: AppColors.groomingGreen,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place.name,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 16,
                                color: Color(0xFFF5A623),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${rating.toStringAsFixed(1)} · ${place.distanceKm.toStringAsFixed(1)} km away',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.inkSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(
                      label: isOpenNow
                          ? AppStrings.filterOpenNow
                          : AppStrings.closedTag,
                      color: isOpenNow
                          ? AppColors.success
                          : AppColors.inkSecondary,
                    ),
                    if (place.supportsAtHome)
                      const _Pill(
                        label: AppStrings.atHomeTag,
                        color: AppColors.blue,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                _InfoItem(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: place.address,
                ),
                const Divider(height: 22, color: AppColors.line),
                _InfoItem(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: place.phone,
                ),
                const Divider(height: 22, color: AppColors.line),
                _InfoItem(
                  icon: Icons.access_time,
                  label: 'Opening hours',
                  value: place.openingHours.displaySummary,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _openDirections(context, place),
                    icon: const Icon(Icons.directions_outlined, size: 18),
                    label: const Text(AppStrings.getDirections),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.line),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            AppStrings.servicesTitle,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (final srv in place.services)
            _ServiceCard(service: srv, place: place),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final GroomingService service;
  final GroomingPlace place;

  const _ServiceCard({required this.service, required this.place});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.booking,
            arguments: BookingScreenArgs(
              type: BookingType.grooming,
              providerId: place.id,
              providerName: place.name,
              providerPhone: place.phone,
              locationAddress: place.address,
              serviceName: service.name,
              durationMinutes: service.durationMinutes,
              servicePriceTnd: service.priceTnd,
              supportsAtHome: service.supportsAtHome && place.supportsAtHome,
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${service.durationMinutes} min',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (service.supportsSalon)
                          const _Pill(
                            label: AppStrings.salonTag,
                            color: AppColors.inkSecondary,
                          ),
                        if (service.supportsAtHome)
                          const _Pill(
                            label: AppStrings.atHomeTag,
                            color: AppColors.blue,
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
                    '${service.priceTnd.toStringAsFixed(0)} ${AppStrings.currency}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.inkSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;

  const _Pill({required this.label, required this.color});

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

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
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
