import '../../../../l10n/app_localizations.dart';

enum VehicleFuel { petrol, diesel, hybrid }

/// One vehicle version a buyer can pick: make → model → year → engine →
/// variant.
class Vehicle {
  const Vehicle({
    required this.make,
    required this.model,
    required this.year,
    required this.engine,
    required this.fuel,
    required this.size,
    required this.variant,
    this.image,
    this.largeImage,
  });

  final String make;
  final String model;
  final String year;

  /// Engine without the fuel, e.g. "1.8L (2ZR-FE)".
  final String engine;
  final VehicleFuel fuel;

  /// Short engine size for summaries, e.g. "1.8L".
  final String size;
  final String variant;

  /// Picture name in assets/images/vehicles, or null for the car icon.
  final String? image;

  /// A sharper picture for the "Selected vehicle" card.
  final String? largeImage;

  String get name => '$make $model';

  String get id => '$make|$model|$year|$engine|${fuel.name}|$variant';

  /// The value of each dropdown, in order. The engine includes the fuel.
  List<String> get fields => [
    make,
    model,
    year,
    '$engine|${fuel.name}',
    variant,
  ];

  String fuelLabel(AppLocalizations l10n) => switch (fuel) {
    VehicleFuel.petrol => l10n.vehicleFuelPetrol,
    VehicleFuel.diesel => l10n.vehicleFuelDiesel,
    VehicleFuel.hybrid => l10n.vehicleFuelHybrid,
  };

  /// "1.8L (2ZR-FE) Petrol".
  String engineLabel(AppLocalizations l10n) => '$engine ${fuelLabel(l10n)}';

  /// "Toyota Corolla GLi • 2018 • 1.8L Petrol".
  String summary(AppLocalizations l10n) =>
      '$name $variant • $year • $size ${fuelLabel(l10n)}';

  /// "2018 • 1.8L • GLi".
  String get details => '$year • $size • $variant';
}

/// Sample vehicles until the catalogue comes from the server. Illustrative
/// only: never use them to claim that a part fits.
abstract final class VehicleCatalog {
  static const List<Vehicle> samples = [
    Vehicle(
      make: 'Toyota',
      model: 'Corolla',
      year: '2018',
      engine: '1.8L (2ZR-FE)',
      fuel: VehicleFuel.petrol,
      size: '1.8L',
      variant: 'GLi',
      image: 'toyota_corolla',
      largeImage: 'selected_corolla',
    ),
    Vehicle(
      make: 'Toyota',
      model: 'Corolla',
      year: '2019',
      engine: '1.8L',
      fuel: VehicleFuel.hybrid,
      size: '1.8L',
      variant: 'Dynamic',
      image: 'toyota_corolla',
      largeImage: 'selected_corolla',
    ),
    Vehicle(
      make: 'Honda',
      model: 'Vezel',
      year: '2020',
      engine: '1.5L',
      fuel: VehicleFuel.hybrid,
      size: '1.5L',
      variant: 'Hybrid',
      image: 'honda_vezel',
    ),
    Vehicle(
      make: 'Mitsubishi',
      model: 'L200',
      year: '2019',
      engine: '2.4L DI-D',
      fuel: VehicleFuel.diesel,
      size: '2.4L',
      variant: 'DI-D',
      image: 'mitsubishi_l200',
    ),
    Vehicle(
      make: 'Peugeot',
      model: '308',
      year: '2020',
      engine: '1.2L PureTech',
      fuel: VehicleFuel.petrol,
      size: '1.2L',
      variant: 'Allure',
      image: 'peugeot_308',
    ),
    Vehicle(
      make: 'Renault',
      model: 'Clio',
      year: '2019',
      engine: '1.0L TCe',
      fuel: VehicleFuel.petrol,
      size: '1.0L',
      variant: 'Zen',
      image: 'renault_clio',
    ),
    Vehicle(
      make: 'Volkswagen',
      model: 'Golf',
      year: '2017',
      engine: '1.6L TDI',
      fuel: VehicleFuel.diesel,
      size: '1.6L',
      variant: 'Comfortline',
      image: 'volkswagen_golf',
    ),
  ];

  static Vehicle? byId(String id) {
    for (final vehicle in samples) {
      if (vehicle.id == id) return vehicle;
    }
    return null;
  }

  static String asset(String name) => 'assets/images/vehicles/$name.png';
}
