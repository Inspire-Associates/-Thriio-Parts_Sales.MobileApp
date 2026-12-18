import 'package:flutter/material.dart';

import '../../../../core/constants/home_assets.dart';
import '../../../../l10n/app_localizations.dart';

/// A part category, shown on Home and on the Categories screen.
class PartCategory {
  const PartCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.sampleCount,
    required this.keywords,
  });

  /// Also the picture's name: `assets/images/categories/<id>.png`.
  final String id;
  final String Function(AppLocalizations l10n) label;

  /// Drawn when the picture fails to load.
  final IconData icon;

  /// Sample number of parts, until the catalogue API gives real ones.
  final int sampleCount;

  /// Parts it holds, in English and French: searching "battery" or
  /// "batterie" finds Electrical.
  final String keywords;

  String get image => HomeAssets.category(id);
}

/// Every category, most bought first. Home shows the first seven.
///
/// The order follows what garages and drivers buy most often: service
/// parts replaced at every visit (filters, oils), then the common
/// breakdowns (battery, alternator, starter), engine and chassis repairs,
/// bodywork after accidents (strong for used parts), and last the parts
/// bought rarely or by choice (accessories, interior).
class PartCategories {
  PartCategories._();

  static final List<PartCategory> all = [
    PartCategory(
      id: 'filters',
      label: (l10n) => l10n.categoryFilters,
      icon: Icons.filter_alt_rounded,
      sampleCount: 520,
      keywords:
          'oil filter air filter cabin pollen fuel filtre huile air habitacle '
          'carburant gasoil',
    ),
    PartCategory(
      id: 'oils_fluids',
      label: (l10n) => l10n.categoryOilsFluids,
      icon: Icons.water_drop_rounded,
      sampleCount: 340,
      keywords:
          'engine oil lubricant coolant antifreeze washer fluid huile moteur '
          'lubrifiant liquide refroidissement antigel lave-glace',
    ),
    PartCategory(
      id: 'electrical',
      label: (l10n) => l10n.categoryElectrical,
      icon: Icons.battery_charging_full_rounded,
      sampleCount: 1100,
      keywords:
          'battery alternator starter spark plug glow plug sensor fuse '
          'batterie alternateur demarreur bougie capteur fusible',
    ),
    PartCategory(
      id: 'engine_parts',
      label: (l10n) => l10n.categoryEngineParts,
      icon: Icons.settings_rounded,
      sampleCount: 1240,
      keywords:
          'engine piston cylinder head gasket injector turbo pump moteur '
          'culasse joint injecteur pompe',
    ),
    PartCategory(
      id: 'suspension',
      label: (l10n) => l10n.categorySuspension,
      icon: Icons.compress_rounded,
      sampleCount: 760,
      keywords:
          'shock absorber spring control arm ball joint steering amortisseur '
          'ressort triangle rotule direction',
    ),
    PartCategory(
      id: 'lighting',
      label: (l10n) => l10n.categoryLighting,
      icon: Icons.highlight_rounded,
      sampleCount: 620,
      keywords:
          'headlight tail light bulb led fog lamp phare feu ampoule '
          'antibrouillard',
    ),
    PartCategory(
      id: 'body_parts',
      label: (l10n) => l10n.categoryBodyParts,
      icon: Icons.directions_car_filled_rounded,
      sampleCount: 1380,
      keywords:
          'bumper door bonnet wing mirror grille pare-chocs porte capot aile '
          'retroviseur calandre',
    ),
    PartCategory(
      id: 'belts_drive',
      label: (l10n) => l10n.categoryBeltsDrive,
      icon: Icons.sync_rounded,
      sampleCount: 290,
      keywords:
          'timing belt kit serpentine tensioner pulley courroie distribution '
          'accessoire galet tendeur poulie',
    ),
    PartCategory(
      id: 'cooling_system',
      label: (l10n) => l10n.categoryCooling,
      icon: Icons.ac_unit_rounded,
      sampleCount: 410,
      keywords:
          'radiator fan water pump thermostat hose radiateur ventilateur '
          'pompe a eau durite',
    ),
    PartCategory(
      id: 'transmission',
      label: (l10n) => l10n.categoryTransmission,
      icon: Icons.settings_input_component_rounded,
      sampleCount: 360,
      keywords:
          'gearbox clutch kit flywheel driveshaft boite de vitesses embrayage '
          'volant moteur cardan',
    ),
    PartCategory(
      id: 'exhaust_system',
      label: (l10n) => l10n.categoryExhaust,
      icon: Icons.air_rounded,
      sampleCount: 300,
      keywords:
          'muffler silencer catalytic converter dpf lambda exhaust '
          'silencieux catalyseur fap sonde echappement',
    ),
    PartCategory(
      id: 'ac_heating',
      label: (l10n) => l10n.categoryAcHeating,
      icon: Icons.thermostat_rounded,
      sampleCount: 280,
      keywords:
          'air conditioning compressor condenser heater blower climatisation '
          'compresseur condenseur chauffage pulseur',
    ),
    PartCategory(
      id: 'accessories',
      label: (l10n) => l10n.categoryAccessories,
      icon: Icons.videocam_rounded,
      sampleCount: 1200,
      keywords:
          'dashcam camera wiper blade floor mat charger essuie-glace tapis '
          'chargeur camera',
    ),
    PartCategory(
      id: 'interior_parts',
      label: (l10n) => l10n.categoryInterior,
      icon: Icons.airline_seat_recline_normal_rounded,
      sampleCount: 500,
      keywords:
          'seat dashboard steering wheel window regulator switch siege '
          'tableau de bord volant leve-vitre interrupteur',
    ),
  ];

  /// Shown on Home, before "More Categories".
  static List<PartCategory> get mostBought => all.take(7).toList();

  static PartCategory? byId(String id) {
    for (final category in all) {
      if (category.id == id) return category;
    }
    return null;
  }
}
