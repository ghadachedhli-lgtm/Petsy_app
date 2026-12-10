import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../core/widgets/places_map/filter_chips_row.dart';
import '../../core/widgets/places_map/places_map_screen.dart';
import '../../data/models/grooming_place.dart';
import '../../providers/grooming_provider.dart';
import 'grooming_detail_screen.dart';

class FindGroomingScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const FindGroomingScreen({super.key, this.onBack});

  @override
  State<FindGroomingScreen> createState() => _FindGroomingScreenState();
}

class _FindGroomingScreenState extends State<FindGroomingScreen> {
  String? _selectedPlaceId;

  @override
  void initState() {
    super.initState();
    final gp = context.read<GroomingProvider>();
    if (gp.status == GroomingStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) => gp.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GroomingProvider>();
    final now = DateTime.now();

    return PlacesMapScreen<GroomingPlace, GroomingFilter>(
      userPosition: gp.userPosition,
      geocodedCenter: gp.geocodedCenter,
      isLocationFallback: gp.isLocationFallback,
      items: gp.places,
      loading: gp.status == GroomingStatus.idle || gp.status == GroomingStatus.loading,
      error: gp.status == GroomingStatus.error ? gp.error : null,
      searchHint: AppStrings.searchGroomingHint,
      sheetTitle: AppStrings.groomingNearYou,
      emptyMessage: AppStrings.noGroomingFound,
      filterOptions: const [
        FilterOption(value: GroomingFilter.nearest, label: AppStrings.filterNearest),
        FilterOption(value: GroomingFilter.openNow, label: AppStrings.filterOpenNow),
        FilterOption(value: GroomingFilter.atHome, label: AppStrings.filterAtHome),
      ],
      selectedFilter: gp.filter,
      onFilterSelected: gp.setFilter,
      onSearchChanged: gp.setSearchQuery,
      onSearchCleared: gp.clearSearch,
      onRetry: gp.load,
      onBack: widget.onBack ??
          (Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null),
      itemPosition: (g) => LatLng(g.lat, g.lng),
      itemId: (g) => g.id,
      selectedItemId: _selectedPlaceId,
      markerBuilder: (g, selected) => Icon(
        Icons.location_on,
        size: selected ? 42 : 34,
        color: g.supportsAtHome ? AppColors.blue : AppColors.ink,
      ),
      onMarkerTap: (g) => setState(() => _selectedPlaceId = g.id),
      cardBuilder: (context, g) => _GroomingCard(
        place: g,
        isOpenNow: g.isOpenAt(now),
        selected: g.id == _selectedPlaceId,
        onTap: () {
          setState(() => _selectedPlaceId = g.id);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GroomingDetailScreen(placeId: g.id),
            ),
          );
        },
      ),
    );
  }
}

class _GroomingCard extends StatelessWidget {
  final GroomingPlace place;
  final bool isOpenNow;
  final bool selected;
  final VoidCallback onTap;

  const _GroomingCard({
    required this.place,
    required this.isOpenNow,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isOpenNow ? AppColors.success : AppColors.inkSecondary;
    final statusLabel = isOpenNow ? AppStrings.openNowTag : AppStrings.closedTag;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.skyLight.withValues(alpha: 0.35) : AppColors.surface,
            border: Border.all(
              color: selected ? AppColors.blue : AppColors.line,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.skyLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.content_cut, color: AppColors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${place.distanceKm.toStringAsFixed(1)} km · ${place.servicesSummary}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Color(0xFFF5A623)),
                        const SizedBox(width: 3),
                        Text(
                          place.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                  if (place.supportsAtHome) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.skyLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        AppStrings.atHomeTag,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
