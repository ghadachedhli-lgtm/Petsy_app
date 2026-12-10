import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../l10n/app_strings.dart';
import '../../theme.dart';
import 'filter_chips_row.dart';
import 'places_search_bar.dart';
import 'results_sheet.dart';

class PlacesMapScreen<T, F> extends StatefulWidget {
  final LatLng? userPosition;
  final LatLng? geocodedCenter;
  final bool isLocationFallback;
  final List<T> items;
  final bool loading;
  final String? error;
  final String searchHint;
  final String sheetTitle;
  final String emptyMessage;
  final List<FilterOption<F>> filterOptions;
  final F selectedFilter;
  final ValueChanged<F> onFilterSelected;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final VoidCallback onRetry;
  final VoidCallback? onBack;
  final List<Widget> trailingActions;
  final LatLng Function(T item) itemPosition;
  final String Function(T item) itemId;
  final String? selectedItemId;
  final Widget Function(T item, bool selected) markerBuilder;
  final ValueChanged<T> onMarkerTap;
  final Widget Function(BuildContext context, T item) cardBuilder;

  const PlacesMapScreen({
    super.key,
    required this.userPosition,
    required this.geocodedCenter,
    required this.isLocationFallback,
    required this.items,
    required this.loading,
    required this.error,
    required this.searchHint,
    required this.sheetTitle,
    required this.emptyMessage,
    required this.filterOptions,
    required this.selectedFilter,
    required this.onFilterSelected,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onRetry,
    this.onBack,
    this.trailingActions = const [],
    required this.itemPosition,
    required this.itemId,
    required this.selectedItemId,
    required this.markerBuilder,
    required this.onMarkerTap,
    required this.cardBuilder,
  });

  @override
  State<PlacesMapScreen<T, F>> createState() => _PlacesMapScreenState<T, F>();
}

class _PlacesMapScreenState<T, F> extends State<PlacesMapScreen<T, F>> {
  final MapController _map = MapController();
  final TextEditingController _searchController = TextEditingController();
  bool _tileError = false;
  LatLng? _lastGeocodedCenter;
  String? _lastSelectedId;

  @override
  void didUpdateWidget(covariant PlacesMapScreen<T, F> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.geocodedCenter != null &&
        widget.geocodedCenter != _lastGeocodedCenter) {
      _lastGeocodedCenter = widget.geocodedCenter;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _map.move(widget.geocodedCenter!, 14);
      });
    }
    if (widget.selectedItemId != null &&
        widget.selectedItemId != _lastSelectedId) {
      _lastSelectedId = widget.selectedItemId;
      for (final item in widget.items) {
        if (widget.itemId(item) == widget.selectedItemId) {
          final target = widget.itemPosition(item);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _map.move(target, 15.5);
          });
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _map.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _recenter() {
    final p = widget.userPosition;
    if (p == null) return;
    _map.move(p, 14);
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.userPosition;
    return Scaffold(
      body: Stack(
        children: [
          if (pos == null)
            const Center(child: CircularProgressIndicator())
          else
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: pos,
                initialZoom: 14,
              ),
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
                MarkerLayer(
                  markers: [
                    Marker(
                      point: pos,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(color: Color(0x44000000), blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                    for (final item in widget.items)
                      Marker(
                        point: widget.itemPosition(item),
                        width: 42,
                        height: 42,
                        child: GestureDetector(
                          onTap: () {
                            final target = widget.itemPosition(item);
                            _map.move(target, 15.5);
                            widget.onMarkerTap(item);
                          },
                          child: widget.markerBuilder(
                            item,
                            widget.itemId(item) == widget.selectedItemId,
                          ),
                        ),
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, top: 68),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          AppStrings.osmAttribution,
                          style: TextStyle(fontSize: 10, color: AppColors.inkSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: PlacesSearchBar(
                          controller: _searchController,
                          hintText: widget.searchHint,
                          onChanged: widget.onSearchChanged,
                          onClear: () {
                            _searchController.clear();
                            widget.onSearchCleared();
                          },
                          onBack: widget.onBack,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _RoundMapButton(
                        icon: Icons.my_location,
                        tooltip: 'Recenter',
                        onTap: _recenter,
                      ),
                      for (final action in widget.trailingActions) ...[
                        const SizedBox(width: 8),
                        action,
                      ],
                    ],
                  ),
                  if (widget.isLocationFallback)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _InfoBanner(
                        icon: Icons.location_off_outlined,
                        text: AppStrings.defaultLocationFallback,
                      ),
                    ),
                  if (_tileError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _InfoBanner(
                        icon: Icons.wifi_off,
                        text: AppStrings.mapTileError,
                        isWarning: true,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ResultsSheet<T, F>(
            title: widget.sheetTitle,
            items: widget.items,
            loading: widget.loading,
            error: widget.error,
            emptyMessage: widget.emptyMessage,
            onRetry: widget.onRetry,
            filterOptions: widget.filterOptions,
            selectedFilter: widget.selectedFilter,
            onFilterSelected: widget.onFilterSelected,
            itemBuilder: widget.cardBuilder,
          ),
        ],
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundMapButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        elevation: 4,
        shadowColor: const Color(0x26000000),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(icon, size: 20, color: AppColors.ink),
            ),
          ),
        ),
      );
}

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isWarning;

  const _InfoBanner({
    required this.icon,
    required this.text,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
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
    );
  }
}
