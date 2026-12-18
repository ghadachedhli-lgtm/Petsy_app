import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../core/widgets/places_map/filter_chips_row.dart';
import 'booking.dart';

enum ServiceFilter {
  nearest,
  openNow,
  is247,
  atHome,
  topRated,
  atMyHome,
  atSitterHome,
}

enum ServiceType {
  vet(
    label: 'Vet',
    sheetTitle: 'Vets near you',
    searchHint: AppStrings.searchVetsHint,
    emptyMessage: 'No vet found nearby',
    pinAsset: AppAssets.pinVet,
    pinColor: AppColors.vetBlue,
    selectorIcon: Icons.local_hospital_rounded,
    bookingType: BookingType.vet,
    filters: [
      FilterOption(
        value: ServiceFilter.nearest,
        label: AppStrings.filterNearest,
      ),
      FilterOption(
        value: ServiceFilter.openNow,
        label: AppStrings.filterOpenNow,
      ),
      FilterOption(value: ServiceFilter.is247, label: AppStrings.filter247),
    ],
  ),
  grooming(
    label: 'Grooming',
    sheetTitle: 'Grooming near you',
    searchHint: AppStrings.searchGroomingHint,
    emptyMessage: 'No grooming found nearby',
    pinAsset: AppAssets.pinGrooming,
    pinColor: AppColors.groomingGreen,
    selectorIcon: Icons.content_cut_rounded,
    bookingType: BookingType.grooming,
    filters: [
      FilterOption(
        value: ServiceFilter.nearest,
        label: AppStrings.filterNearest,
      ),
      FilterOption(
        value: ServiceFilter.openNow,
        label: AppStrings.filterOpenNow,
      ),
      FilterOption(value: ServiceFilter.atHome, label: AppStrings.filterAtHome),
    ],
  ),
  petSitting(
    label: 'Pet sitting',
    sheetTitle: 'Pet sitting near you',
    searchHint: AppStrings.searchSittersHint,
    emptyMessage: 'No pet sitting found nearby',
    pinAsset: AppAssets.pinPetSitter,
    pinColor: AppColors.sittingOrange,
    selectorIcon: Icons.home_rounded,
    bookingType: BookingType.petSitting,
    filters: [
      FilterOption(
        value: ServiceFilter.nearest,
        label: AppStrings.filterNearest,
      ),
      FilterOption(
        value: ServiceFilter.topRated,
        label: AppStrings.filterTopRated,
      ),
      FilterOption(
        value: ServiceFilter.atMyHome,
        label: AppStrings.filterAtMyHome,
      ),
      FilterOption(
        value: ServiceFilter.atSitterHome,
        label: AppStrings.filterAtSitterHome,
      ),
    ],
  );

  final String label;
  final String sheetTitle;
  final String searchHint;
  final String emptyMessage;
  final String pinAsset;
  final Color pinColor;
  final IconData selectorIcon;
  final BookingType bookingType;
  final List<FilterOption<ServiceFilter>> filters;

  const ServiceType({
    required this.label,
    required this.sheetTitle,
    required this.searchHint,
    required this.emptyMessage,
    required this.pinAsset,
    required this.pinColor,
    required this.selectorIcon,
    required this.bookingType,
    required this.filters,
  });
}
