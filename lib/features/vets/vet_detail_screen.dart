import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../data/models/booking.dart';
import '../../data/models/service_type.dart';
import '../../data/models/vet.dart';
import '../../providers/booking_provider.dart';
import '../../providers/services_provider.dart';
import '../bookings/booking_screen.dart';

class VetDetailScreen extends StatelessWidget {
  final String vetId;

  const VetDetailScreen({super.key, required this.vetId});

  Future<void> _openDirections(BuildContext context, Vet vet) async {
    final geoUri = Uri.parse(
      'geo:${vet.lat},${vet.lng}?q=${vet.lat},${vet.lng}(${Uri.encodeComponent(vet.name)})',
    );
    final webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${vet.lat},${vet.lng}',
    );
    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps application.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ServicesProvider>();
    final bp = context.watch<BookingProvider>();
    final vet = sp.vetById(vetId);
    if (vet == null) {
      return const Scaffold(body: Center(child: Text('Clinic not found.')));
    }
    final isOpenNow = vet.isOpenAt(DateTime.now());
    final rating = bp.recomputeProviderRating(
      providerId: vet.id,
      baseRating: vet.rating,
      baseCount: 3,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Vet Details',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        actions: [
          IconButton(
            icon: Icon(
              vet.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: vet.isFavorite ? AppColors.danger : AppColors.ink,
            ),
            onPressed: () => sp.toggleFavorite(ServiceType.vet, vet.id),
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
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: vet.isEmergency
                            ? AppColors.danger.withValues(alpha: 0.12)
                            : AppColors.skyLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.local_hospital_outlined,
                        size: 28,
                        color: vet.isEmergency
                            ? AppColors.danger
                            : AppColors.blue,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vet.name,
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
                                '${rating.toStringAsFixed(1)} · ${vet.distanceKm.toStringAsFixed(1)} km away',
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
                    _TagPill(
                      label: isOpenNow
                          ? AppStrings.filterOpenNow
                          : AppStrings.closedTag,
                      color: isOpenNow
                          ? AppColors.success
                          : AppColors.inkSecondary,
                    ),
                    if (vet.is24x7)
                      const _TagPill(
                        label: AppStrings.open247Tag,
                        color: AppColors.blue,
                      ),
                    if (vet.isEmergency)
                      const _TagPill(
                        label: 'Emergency',
                        color: AppColors.danger,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Info card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: vet.address,
                ),
                const Divider(height: 22, color: AppColors.line),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: vet.phone,
                ),
                const Divider(height: 22, color: AppColors.line),
                _InfoRow(
                  icon: Icons.access_time,
                  label: 'Opening hours',
                  value: vet.openingHours.displaySummary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Specialties
          if (vet.specialties.isNotEmpty) ...[
            const Text(
              'Specialties',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in vet.specialties)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.skyLight.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      s,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // Primary blue button: Book appointment
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.booking,
                  arguments: BookingScreenArgs(
                    type: BookingType.vet,
                    providerId: vet.id,
                    providerName: vet.name,
                    providerPhone: vet.phone,
                    locationAddress: vet.address,
                    serviceName: 'Veterinary consultation',
                    durationMinutes: 30,
                    servicePriceTnd: vet.consultationFeeTnd,
                    supportsAtHome: false,
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text(AppStrings.bookAppointment),
            ),
          ),
          const SizedBox(height: 12),

          // Secondary outlined button: Get directions
          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: () => _openDirections(context, vet),
              icon: const Icon(Icons.directions_outlined),
              label: const Text(AppStrings.getDirections),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.line, width: 1.5),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;
  final Color color;

  const _TagPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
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
