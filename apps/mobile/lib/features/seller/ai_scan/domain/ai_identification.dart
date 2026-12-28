import '../../listings/domain/seller_listing.dart' show ListingCondition;

/// What the AI analysis read from the photos of a part.
class AiIdentification {
  const AiIdentification({
    required this.title,
    required this.partName,
    required this.category,
    required this.confidence,
    required this.brand,
    required this.oemNumber,
    this.condition,
    this.description = '',
    this.brandLogo,
    this.categorySlug,
    this.ocr,
    this.compatibility,
    this.price,
  });

  /// The heading, e.g. "Headlight (Left Side)".
  final String title;

  /// The name for the listing, e.g. "Headlight (Left)".
  final String partName;

  /// The category's name, e.g. "Headlights".
  final String category;

  /// From 0 to 1.
  final double confidence;

  final String brand;

  /// Asset shown before the [brand], if there is one.
  final String? brandLogo;

  final String oemNumber;

  /// Null when the photos don't tell.
  final ListingCondition? condition;

  /// A text for the listing, for the seller to check.
  final String description;

  /// The category in the API's catalogue, to choose it in the listing.
  final String? categorySlug;

  /// What was read from the part's label. Null when no photo shows one.
  final OcrReading? ocr;

  /// The vehicles the part fits. Null when none were found.
  final VehicleCompatibility? compatibility;

  /// Null when there are too few similar parts to tell.
  final PriceSuggestion? price;
}

/// What similar parts sell for, and the price to ask.
class PriceSuggestion {
  const PriceSuggestion({
    required this.lowestCents,
    required this.averageCents,
    required this.highestCents,
    required this.suggestedCents,
    required this.similarListings,
  });

  final int lowestCents;
  final int averageCents;
  final int highestCents;
  final int suggestedCents;

  /// How many listings it was estimated from.
  final int similarListings;

  /// Where a price stands: 0 is the lowest, 1 the highest.
  double positionOf(int cents) => highestCents <= lowestCents
      ? 0.5
      : ((cents - lowestCents) / (highestCents - lowestCents)).clamp(0.0, 1.0);

  /// One step along the range: a euro, or ten cents when it is short.
  int get stepCents => highestCents - lowestCents >= 2000 ? 100 : 10;

  /// The round price at [position]; exactly the suggested one next to it.
  int priceAt(double position) {
    final cents =
        lowestCents + (highestCents - lowestCents) * position.clamp(0.0, 1.0);
    if ((cents - suggestedCents).abs() <= stepCents / 2) return suggestedCents;
    // The ends themselves may not be round.
    return ((cents / stepCents).round() * stepCents).clamp(
      lowestCents,
      highestCents,
    );
  }
}

/// The vehicles a part fits, from its OEM number.
class VehicleCompatibility {
  const VehicleCompatibility({required this.partTitle, required this.vehicles});

  /// The part in full, e.g. "Headlight Assembly (Left Side)".
  final String partTitle;

  /// Best match first.
  final List<CompatibleVehicle> vehicles;
}

class CompatibleVehicle {
  const CompatibleVehicle({
    required this.make,
    required this.model,
    required this.yearFrom,
    required this.yearTo,
    required this.confidence,
    this.imageAsset,
  });

  final String make;
  final String model;
  final int yearFrom;
  final int yearTo;

  /// From 0 to 1.
  final double confidence;

  final String? imageAsset;

  String get name => '$make $model';

  String get years => '$yearFrom – $yearTo';
}

/// The text read from the label of a part (OCR).
class OcrReading {
  const OcrReading({
    required this.oemNumber,
    required this.brand,
    required this.partName,
    this.brandLogo,
    this.labelPhoto = 0,
    this.labelAsset,
  });

  final String oemNumber;
  final String brand;

  /// Asset shown before the [brand], if there is one.
  final String? brandLogo;
  final String partName;

  /// Which of the seller's photos shows the label.
  final int labelPhoto;

  /// A sample label shown instead of the seller's photo.
  final String? labelAsset;
}
