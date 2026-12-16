import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/home_assets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/part_summary.dart';

class HomeCategory {
  const HomeCategory({
    required this.id,
    required this.label,
    required this.icon,
    this.imageAsset,
    this.isMore = false,
  });

  final String id;
  final String Function(AppLocalizations l10n) label;
  final IconData icon;
  final String? imageAsset;
  final bool isMore;
}

class HomeSampleData {
  HomeSampleData._();

  // ==========================================
  // Product Categories
  // ==========================================

  static final List<HomeCategory> categories = [
    HomeCategory(
      id: 'engine',
      label: (l10n) => l10n.categoryEngineParts,
      icon: Icons.settings_rounded,
      imageAsset: HomeAssets.engineParts,
    ),

    HomeCategory(
      id: 'electrical',
      label: (l10n) => l10n.categoryElectrical,
      icon: Icons.battery_charging_full_rounded,
      imageAsset: HomeAssets.electrical,
    ),

    HomeCategory(
      id: 'suspension',
      label: (l10n) => l10n.categorySuspension,
      icon: Icons.compress_rounded,
      imageAsset: HomeAssets.suspension,
    ),

    HomeCategory(
      id: 'body',
      label: (l10n) => l10n.categoryBodyParts,
      icon: Icons.directions_car_filled_rounded,
      imageAsset: HomeAssets.bodyParts,
    ),

    HomeCategory(
      id: 'lighting',
      label: (l10n) => l10n.categoryLighting,
      icon: Icons.lightbulb_rounded,
      imageAsset: HomeAssets.lighting,
    ),

    HomeCategory(
      id: 'filters',
      label: (l10n) => l10n.categoryFilters,
      icon: Icons.filter_alt_rounded,
      imageAsset: HomeAssets.filters,
    ),

    HomeCategory(
      id: 'belts',
      label: (l10n) => l10n.categoryBeltsDrive,
      icon: Icons.sync_rounded,
      imageAsset: HomeAssets.beltsDrive,
    ),

    HomeCategory(
      id: 'more',
      label: (l10n) => l10n.categoryMore,
      icon: Icons.grid_view_rounded,
      isMore: true,
    ),
  ];

  // ==========================================
  // Featured Products
  // ==========================================

  static const List<PartSummary> featuredParts = [
    PartSummary(
      id: 'p-1002',
      name: 'Engine Oil Filter',
      vehicle: 'Renault Clio V',
      condition: PartCondition.brandNew,
      priceInCents: 8500,
      icon: Icons.oil_barrel_rounded,
      imageAsset: HomeAssets.engineOilFilter,
    ),

    PartSummary(
      id: 'p-1003',
      name: 'Air Filter',
      vehicle: 'Peugeot 208',
      condition: PartCondition.brandNew,
      priceInCents: 3900,
      icon: Icons.air_rounded,
      imageAsset: HomeAssets.airFilter,
    ),

    PartSummary(
      id: 'p-1001',
      name: 'Alternator (Valeo)',
      vehicle: 'Renault Clio IV',
      condition: PartCondition.used,
      priceInCents: 11900,
      icon: Icons.settings_rounded,
      imageAsset: AppAssets.onboardingAlternator,
    ),

    PartSummary(
      id: 'p-1004',
      name: 'LED Headlight (Left)',
      vehicle: 'Peugeot 308',
      condition: PartCondition.used,
      priceInCents: 18900,
      icon: Icons.highlight_rounded,
      imageAsset: HomeAssets.lighting,
    ),

    PartSummary(
      id: 'p-1005',
      name: 'Car Battery 12V 70Ah',
      vehicle: 'Citroën C3',
      condition: PartCondition.brandNew,
      priceInCents: 10900,
      icon: Icons.battery_charging_full_rounded,
      imageAsset: HomeAssets.electrical,
    ),

    PartSummary(
      id: 'p-1006',
      name: 'Spark Plug Set (4)',
      vehicle: 'Volkswagen Golf 7',
      condition: PartCondition.brandNew,
      priceInCents: 3200,
      icon: Icons.bolt_rounded,
    ),
  ];
}
