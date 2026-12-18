import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_assets.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../core/utils/geo_utils.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/service_card.dart';
import '../../core/widgets/upcoming_card.dart';
import '../../data/models/service_type.dart';
import '../../data/models/vet.dart';
import '../../data/repositories/vet_repository.dart';
import '../../data/services/location_service.dart';
import '../../providers/booking_provider.dart';
import '../../providers/home_tab_provider.dart';
import '../../providers/services_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _precached = false;
  List<Vet> _nearbyVets = const [];

  @override
  void initState() {
    super.initState();
    _loadNearbyVets();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(AppAssets.vetBg), context);
      precacheImage(const AssetImage(AppAssets.groomingBg), context);
      precacheImage(const AssetImage(AppAssets.petSittingBg), context);
    }
  }

  Future<void> _loadNearbyVets() async {
    final sp = context.read<ServicesProvider>();
    final center = sp.userPosition ?? LocationService.defaultCenter;
    final raw = await MockVetRepository().getVets();
    final withDist =
        raw
            .map(
              (v) => v.copyWith(
                distanceKm: haversineKm(
                  lat1: center.latitude,
                  lng1: center.longitude,
                  lat2: v.lat,
                  lng2: v.lng,
                ),
              ),
            )
            .toList()
          ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    if (mounted) {
      setState(() => _nearbyVets = withDist.take(5).toList());
    }
  }

  void _openService(BuildContext context, ServiceType type) {
    context.read<ServicesProvider>().selectService(type);
    context.read<HomeTabProvider>().setIndex(1);
  }

  @override
  Widget build(BuildContext context) {
    final bookings = context.watch<BookingProvider>();
    final nextBooking = bookings.nextUpcomingBooking;
    final now = DateTime.now();

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            14,
            AppSpacing.pageHorizontal,
            110,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header: Avatar + "Good morning, Pet Lover 👋" | Location chip + Bell
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.read<HomeTabProvider>().setIndex(3),
                    child: Semantics(
                      label: 'Open profile',
                      button: true,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF38BDF8), AppColors.blue],
                          ),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // TODO: Replace fallback name with user's saved name when profile editing is added.
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good morning,',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Pet Lover 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // TODO: Reverse-geocode userPosition into live city name.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppShadows.soft,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: AppColors.blue,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'La Marsa',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.surface,
                    shape: const CircleBorder(),
                    elevation: 1,
                    shadowColor: const Color(0x14000000),
                    child: IconButton(
                      tooltip: 'Notifications',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No new notifications.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 20,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Soft-shadow search bar -> opens Explore / Services tab
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: AppShadows.soft,
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(26),
                    onTap: () => context.read<HomeTabProvider>().setIndex(1),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.inkSecondary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppStrings.homeSearchHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.inkSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // 3. Services: Hero "Find a vet" + 2 equal side-by-side ("Grooming" & "Pet sitting")
              const SectionHeader(title: AppStrings.homeServicesTitle),
              const SizedBox(height: AppSpacing.cardGap),
              ServiceCard(
                imageAsset: AppAssets.vetBg,
                tint: AppColors.vetBlue,
                iconAsset: AppAssets.vetIcon,
                fallbackIcon: Icons.local_hospital_rounded,
                iconColor: AppColors.vetBlue,
                title: AppStrings.shortcutFindVet,
                subtitle: AppStrings.shortcutFindVetSub,
                height: 180,
                onTap: () => _openService(context, ServiceType.vet),
              ),
              const SizedBox(height: AppSpacing.cardGap),
              Row(
                children: [
                  Expanded(
                    child: ServiceCard(
                      imageAsset: AppAssets.groomingBg,
                      tint: AppColors.groomingGreen,
                      iconAsset: AppAssets.groomingIcon,
                      fallbackIcon: Icons.content_cut_rounded,
                      iconColor: AppColors.groomingGreen,
                      title: AppStrings.shortcutGrooming,
                      subtitle: AppStrings.shortcutGroomingSub,
                      height: 152,
                      onTap: () => _openService(context, ServiceType.grooming),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.cardGap),
                  Expanded(
                    child: ServiceCard(
                      imageAsset: AppAssets.petSittingBg,
                      tint: AppColors.sittingOrange,
                      iconAsset: AppAssets.petSittingIcon,
                      fallbackIcon: Icons.home_rounded,
                      iconColor: AppColors.sittingOrange,
                      title: AppStrings.shortcutPetSitting,
                      subtitle: AppStrings.shortcutPetSittingSub,
                      height: 152,
                      onTap: () =>
                          _openService(context, ServiceType.petSitting),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // 4. Upcoming section
              SectionHeader(
                title: AppStrings.upcomingBookingTitle,
                actionLabel: 'See all',
                onActionTap: () => context.read<HomeTabProvider>().setIndex(2),
              ),
              const SizedBox(height: AppSpacing.cardGap),
              if (nextBooking != null)
                UpcomingCard(
                  booking: nextBooking,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.bookingDetail,
                    arguments: nextBooking.id,
                  ),
                )
              else
                UpcomingEmptyCard(
                  onExplore: () => context.read<HomeTabProvider>().setIndex(1),
                ),
              const SizedBox(height: AppSpacing.sectionGap),

              // 5. Near you horizontal clinic cards
              if (_nearbyVets.isNotEmpty) ...[
                SectionHeader(
                  title: AppStrings.nearYouTitle,
                  actionLabel: AppStrings.seeMap,
                  onActionTap: () => _openService(context, ServiceType.vet),
                ),
                const SizedBox(height: AppSpacing.cardGap),
                SizedBox(
                  height: 118,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _nearbyVets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final v = _nearbyVets[i];
                      final isOpen = v.isOpenAt(now);
                      return _NearYouVetCard(
                        vet: v,
                        isOpen: isOpen,
                        onTap: () async {
                          await context.read<ServicesProvider>().selectService(
                            ServiceType.vet,
                          );
                          if (!context.mounted) return;
                          Navigator.of(context)
                              .pushNamed(AppRoutes.vetDetail, arguments: v.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NearYouVetCard extends StatelessWidget {
  final Vet vet;
  final bool isOpen;
  final VoidCallback onTap;

  const _NearYouVetCard({
    required this.vet,
    required this.isOpen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 215,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        vet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (isOpen
                                    ? AppColors.success
                                    : AppColors.inkSecondary)
                                .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isOpen ? AppStrings.openNowTag : AppStrings.closedTag,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isOpen
                              ? AppColors.success
                              : AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${vet.distanceKm.toStringAsFixed(1)} km · ${vet.shortDescription}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Color(0xFFF5A623)),
                    const SizedBox(width: 4),
                    Text(
                      vet.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
