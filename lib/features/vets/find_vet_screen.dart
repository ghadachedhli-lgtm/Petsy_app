import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../core/widgets/places_map/filter_chips_row.dart';
import '../../core/widgets/places_map/places_map_screen.dart';
import '../../data/models/vet.dart';
import '../../providers/vet_provider.dart';
import 'vet_detail_screen.dart';

class FindVetScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const FindVetScreen({super.key, this.onBack});

  @override
  State<FindVetScreen> createState() => _FindVetScreenState();
}

class _FindVetScreenState extends State<FindVetScreen> {
  String? _selectedVetId;

  @override
  void initState() {
    super.initState();
    final vets = context.read<VetProvider>();
    if (vets.status == VetStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) => vets.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final vp = context.watch<VetProvider>();
    final now = DateTime.now();

    return PlacesMapScreen<Vet, VetFilter>(
      userPosition: vp.userPosition,
      geocodedCenter: vp.geocodedCenter,
      isLocationFallback: vp.isLocationFallback,
      items: vp.vets,
      loading: vp.status == VetStatus.idle || vp.status == VetStatus.loading,
      error: vp.status == VetStatus.error ? vp.error : null,
      searchHint: AppStrings.searchVetsHint,
      sheetTitle: AppStrings.vetsNearYou,
      emptyMessage: AppStrings.noVetsFound,
      filterOptions: const [
        FilterOption(value: VetFilter.nearest, label: AppStrings.filterNearest),
        FilterOption(value: VetFilter.openNow, label: AppStrings.filterOpenNow),
        FilterOption(value: VetFilter.is247, label: AppStrings.filter247),
      ],
      selectedFilter: vp.filter,
      onFilterSelected: vp.setFilter,
      onSearchChanged: vp.setSearchQuery,
      onSearchCleared: vp.clearSearch,
      onRetry: vp.load,
      onBack: widget.onBack ??
          (Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null),
      itemPosition: (v) => LatLng(v.lat, v.lng),
      itemId: (v) => v.id,
      selectedItemId: _selectedVetId,
      markerBuilder: (v, selected) => Icon(
        Icons.location_on,
        size: selected ? 42 : 34,
        color: v.isEmergency ? AppColors.danger : AppColors.blue,
      ),
      onMarkerTap: (v) => setState(() => _selectedVetId = v.id),
      cardBuilder: (context, v) => _VetCard(
        vet: v,
        isOpenNow: v.isOpenAt(now),
        selected: v.id == _selectedVetId,
        onTap: () {
          setState(() => _selectedVetId = v.id);
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => VetDetailScreen(vetId: v.id)),
          );
        },
      ),
    );
  }
}

class _VetCard extends StatelessWidget {
  final Vet vet;
  final bool isOpenNow;
  final bool selected;
  final VoidCallback onTap;

  const _VetCard({
    required this.vet,
    required this.isOpenNow,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = vet.is24x7
        ? AppColors.blue
        : (isOpenNow ? AppColors.success : AppColors.inkSecondary);
    final badgeLabel = vet.is24x7
        ? AppStrings.open247Tag
        : (isOpenNow ? AppStrings.openNowTag : AppStrings.closedTag);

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
                  color: vet.isEmergency
                      ? AppColors.danger.withValues(alpha: 0.12)
                      : AppColors.skyLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.local_hospital_outlined,
                  color: vet.isEmergency ? AppColors.danger : AppColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${vet.distanceKm.toStringAsFixed(1)} km · ${vet.shortDescription}',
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
                          vet.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
