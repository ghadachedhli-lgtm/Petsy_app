import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/places_map/filter_chips_row.dart';
import '../../core/widgets/services_map/service_pin.dart';
import '../../core/widgets/services_map/service_selector.dart';
import '../../data/models/service_type.dart';
import '../../providers/booking_provider.dart';
import '../../providers/services_provider.dart';

class ServicesMapScreen extends StatefulWidget {
  const ServicesMapScreen({super.key});

  @override
  State<ServicesMapScreen> createState() => _ServicesMapScreenState();
}

class _ServicesMapScreenState extends State<ServicesMapScreen> {
  final MapController _map = MapController();
  final TextEditingController _searchCtrl = TextEditingController();
  final GlobalKey<PopupMenuButtonState<ServiceType?>> _selectorKey =
      GlobalKey<PopupMenuButtonState<ServiceType?>>();
  final Map<String, GlobalKey> _cardKeys = {};

  bool _tileError = false;
  ServiceType? _lastService;
  LatLng? _lastGeocodedCenter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ServicesProvider>().ensureLocation();
    });
  }

  @override
  void dispose() {
    _map.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Marker _buildMarker(
    ServicesProvider sp,
    ServicePlaceItem item, {
    required bool selected,
  }) {
    return Marker(
      point: LatLng(item.lat, item.lng),
      width: ServicePin.pinSize,
      height: ServicePin.pinSize,
      alignment: Marker.computePixelAlignment(
        width: ServicePin.pinSize,
        height: ServicePin.pinSize,
        left: ServicePin.tipX,
        top: ServicePin.tipY,
      ),
      child: ServicePin(
        serviceType: item.serviceType,
        placeName: item.name,
        selected: selected,
        show24Badge: item.hasEmergencyBadge,
        onTap: () => _focusItem(sp, item),
      ),
    );
  }

  void _handleServiceChange(ServicesProvider sp, ServiceType? next) {
    _searchCtrl.clear();
    sp.selectService(next);
  }

  void _focusItem(ServicesProvider sp, ServicePlaceItem item) {
    sp.selectItem(item.id);
    _map.move(LatLng(item.lat, item.lng), 15.5);
    final key = _cardKeys[item.id];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  void _openDetail(BuildContext context, ServicePlaceItem item) {
    switch (item.serviceType) {
      case ServiceType.vet:
        Navigator.of(context)
            .pushNamed(AppRoutes.vetDetail, arguments: item.id);
      case ServiceType.grooming:
        Navigator.of(context)
            .pushNamed(AppRoutes.groomingDetail, arguments: item.id);
      case ServiceType.petSitting:
        Navigator.of(context)
            .pushNamed(AppRoutes.sitterDetail, arguments: item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ServicesProvider>();
    final bp = context.watch<BookingProvider>();
    final service = sp.selectedService;

    if (_lastService != service) {
      _lastService = service;
      if (sp.searchQuery.isEmpty && _searchCtrl.text.isNotEmpty) {
        _searchCtrl.clear();
      }
    }

    if (sp.geocodedCenter != null && sp.geocodedCenter != _lastGeocodedCenter) {
      _lastGeocodedCenter = sp.geocodedCenter;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _map.move(sp.geocodedCenter!, 14);
      });
    }

    final pos = sp.userPosition;
    final items = sp.visibleItems;

    return Scaffold(
      body: Stack(
        children: [
          if (pos == null)
            const Center(child: CircularProgressIndicator())
          else
            FlutterMap(
              mapController: _map,
              options: MapOptions(initialCenter: pos, initialZoom: 14),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.petsy_app',
                  errorTileCallback: (_, _, _) {
                    if (!_tileError && mounted) {
                      setState(() => _tileError = true);
                    }
                  },
                ),
                // User position blue dot with accuracy halo
                MarkerLayer(
                  markers: [
                    Marker(
                      point: pos,
                      width: 44,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.blue.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: AppColors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x44000000),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (service != null && items.isNotEmpty)
                  MarkerClusterLayerWidget(
                    options: MarkerClusterLayerOptions(
                      maxClusterRadius: 45,
                      size: const Size(42, 42),
                      markers: [
                        // Build unselected markers first, selected marker last so it renders on top
                        for (final item in items)
                          if (item.id != sp.selectedItemId)
                            _buildMarker(sp, item, selected: false),
                        for (final item in items)
                          if (item.id == sp.selectedItemId)
                            _buildMarker(sp, item, selected: true),
                      ],
                      builder: (context, markers) => Container(
                        decoration: BoxDecoration(
                          color: service.pinColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: const [
                            BoxShadow(color: Color(0x33000000), blurRadius: 6),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            markers.length.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.topLeft,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, top: 66),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          AppStrings.osmAttribution,
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

          // Top floating bar: search field + ServiceSelector
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: AppColors.surface,
                          elevation: 4,
                          shadowColor: const Color(0x26000000),
                          borderRadius: BorderRadius.circular(26),
                          child: Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search,
                                  size: 20,
                                  color: AppColors.inkSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _searchCtrl,
                                    readOnly: service == null,
                                    onTap: () {
                                      if (service == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  AppStrings.chooseServiceFirst,
                                                ),
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                        _selectorKey.currentState
                                            ?.showButtonMenu();
                                      }
                                    },
                                    onChanged: sp.setSearchQuery,
                                    style: const TextStyle(fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText:
                                          service?.searchHint ??
                                          AppStrings.chooseServiceFirst,
                                      hintStyle: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.inkSecondary,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                if (_searchCtrl.text.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      _searchCtrl.clear();
                                      sp.clearSearch();
                                    },
                                    child: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: AppColors.inkSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ServiceSelector(
                        menuKey: _selectorKey,
                        selected: service,
                        onChanged: (s) => _handleServiceChange(sp, s),
                      ),
                    ],
                  ),
                  if (sp.isLocationFallback)
                    _BannerPill(
                      icon: Icons.location_off_outlined,
                      text: AppStrings.defaultLocationFallback,
                    ),
                  if (_tileError)
                    _BannerPill(
                      icon: Icons.wifi_off,
                      text: AppStrings.mapTileError,
                      isWarning: true,
                    ),
                ],
              ),
            ),
          ),

          // Recenter floating button above the sheet
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).size.height * 0.42 + 12,
            child: Material(
              color: AppColors.surface,
              elevation: 4,
              shadowColor: const Color(0x26000000),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  if (pos != null) _map.move(pos, 14);
                },
                child: const SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(
                    Icons.my_location,
                    size: 20,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ),

          // Draggable bottom sheet
          DraggableScrollableSheet(
            initialChildSize: 0.40,
            minChildSize: 0.16,
            maxChildSize: 0.85,
            builder: (context, scrollController) => Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 16,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: service == null
                    ? _InitialEmptySheet(
                        key: const ValueKey('empty-service'),
                        scrollController: scrollController,
                        onSelectService: (s) => _handleServiceChange(sp, s),
                      )
                    : ListView(
                        key: ValueKey('service-${service.name}'),
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.line,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  service.sheetTitle,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (!sp.loadingPlaces && sp.error == null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.skyLight,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    '${items.length} found',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.blue,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          FilterChipsRow<ServiceFilter>(
                            options: service.filters,
                            selected: sp.filter,
                            onSelected: sp.setFilter,
                          ),
                          const SizedBox(height: 14),
                          if (sp.loadingPlaces)
                            const Padding(
                              padding: EdgeInsets.all(28),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (sp.error != null)
                            EmptyStateView(
                              icon: Icons.error_outline,
                              title: sp.error!,
                              actionLabel: 'Try again',
                              onAction: () => sp.selectService(service),
                            )
                          else if (items.isEmpty)
                            EmptyStateView(
                              icon: Icons.search_off_rounded,
                              title: service.emptyMessage,
                              subtitle: AppStrings.widenSearchHint,
                            )
                          else
                            for (final item in items) ...[
                              _UnifiedPlaceCard(
                                key: _cardKeys.putIfAbsent(
                                  item.id,
                                  () => GlobalKey(),
                                ),
                                item: item,
                                rating: bp.recomputeProviderRating(
                                  providerId: item.id,
                                  baseRating: item.rating,
                                  baseCount: item.baseReviewCount,
                                ),
                                selected: item.id == sp.selectedItemId,
                                onTap: () => _focusItem(sp, item),
                                onViewDetails: () => _openDetail(context, item),
                              ),
                            ],
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialEmptySheet extends StatelessWidget {
  final ScrollController scrollController;
  final ValueChanged<ServiceType> onSelectService;

  const _InitialEmptySheet({
    super.key,
    required this.scrollController,
    required this.onSelectService,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Icon(Icons.map_outlined, size: 42, color: AppColors.blue),
        const SizedBox(height: 12),
        const Text(
          AppStrings.chooseServiceEmptyTitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            for (var i = 0; i < ServiceType.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _QuickServiceButton(
                  service: ServiceType.values[i],
                  onTap: () => onSelectService(ServiceType.values[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _QuickServiceButton extends StatelessWidget {
  final ServiceType service;
  final VoidCallback onTap;

  const _QuickServiceButton({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: service.pinColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: service.pinColor.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Image.asset(
              service.pinAsset,
              width: 34,
              height: 34,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
            ),
            const SizedBox(height: 6),
            Text(
              service.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnifiedPlaceCard extends StatelessWidget {
  final ServicePlaceItem item;
  final double rating;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onViewDetails;

  const _UnifiedPlaceCard({
    super.key,
    required this.item,
    required this.rating,
    required this.selected,
    required this.onTap,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = item.primaryTagIsBlue
        ? AppColors.blue
        : (item.isOpenNow ? AppColors.success : AppColors.inkSecondary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.skyLight.withValues(alpha: 0.35)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? item.serviceType.pinColor : AppColors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: item.serviceType.pinColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      item.serviceType.selectorIcon,
                      color: item.serviceType.pinColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.distanceKm.toStringAsFixed(1)} km · ${item.subtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 14,
                              color: Color(0xFFF5A623),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (item.isVerified) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.verified,
                                size: 14,
                                color: AppColors.success,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (item.pricePerDayTnd != null)
                        Text(
                          '${formatCurrency(item.pricePerDayTnd!)}${AppStrings.perDay}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue,
                          ),
                        ),
                      if (item.primaryTag != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.primaryTag!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      if (item.secondaryTag != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skyLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.secondaryTag!,
                            style: const TextStyle(
                              fontSize: 10,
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
              if (selected) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: FilledButton(
                    onPressed: onViewDetails,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(AppStrings.viewDetails),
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

class _BannerPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isWarning;

  const _BannerPill({
    required this.icon,
    required this.text,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: isWarning ? const Color(0xFFFFF3E0) : AppColors.surface,
        elevation: 2,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isWarning ? AppColors.danger : AppColors.blue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 12, color: AppColors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
