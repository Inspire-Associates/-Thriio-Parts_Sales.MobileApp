import '../../listings/domain/seller_listing.dart';
import 'ai_identification.dart';
import 'part_packaging.dart';

/// The listing's details on the results screen: what the AI found, with the
/// seller's changes. Empty or null is still to be added.
class AiPartDetails {
  const AiPartDetails({
    required this.partName,
    required this.categoryName,
    this.categorySlug,
    this.categoryId,
    required this.brand,
    required this.oemNumber,
    this.condition,
    this.priceCents,
    this.quantity = 1,
    this.description = '',
    this.storageLocation = '',
    this.suggestedVehicles = const [],
    this.fitments = const [],
    this.packaging = const PartPackaging(),
  });

  /// The analysis can't know the price or the storage location.
  factory AiPartDetails.of(AiIdentification result) => AiPartDetails(
    partName: result.partName,
    categoryName: result.category,
    categorySlug: result.categorySlug,
    brand: result.brand,
    oemNumber: result.oemNumber,
    condition: result.condition,
    description: result.description,
    suggestedVehicles: result.compatibility?.vehicles ?? const [],
  );

  /// Changed on the screens after the results; null keeps what is there.
  AiPartDetails copyWith({
    String? categoryId,
    int? priceCents,
    List<CompatibleVehicle>? suggestedVehicles,
    List<ListingFitment>? fitments,
    PartPackaging? packaging,
  }) => AiPartDetails(
    partName: partName,
    categoryName: categoryName,
    categorySlug: categorySlug,
    categoryId: categoryId ?? this.categoryId,
    brand: brand,
    oemNumber: oemNumber,
    condition: condition,
    priceCents: priceCents ?? this.priceCents,
    quantity: quantity,
    description: description,
    storageLocation: storageLocation,
    suggestedVehicles: suggestedVehicles ?? this.suggestedVehicles,
    fitments: fitments ?? this.fitments,
    packaging: packaging ?? this.packaging,
  );

  /// Whether what the seller can edit on the review is the same.
  bool sameAs(AiPartDetails other) =>
      partName == other.partName &&
      categoryName == other.categoryName &&
      categorySlug == other.categorySlug &&
      categoryId == other.categoryId &&
      brand == other.brand &&
      oemNumber == other.oemNumber &&
      condition == other.condition &&
      priceCents == other.priceCents &&
      quantity == other.quantity &&
      description == other.description &&
      storageLocation == other.storageLocation;

  final String partName;
  final String categoryName;

  /// The AI's category in the catalogue, unless the seller chose one.
  final String? categorySlug;

  /// Set when the seller chose the category.
  final String? categoryId;
  final String brand;
  final String oemNumber;
  final ListingCondition? condition;
  final int? priceCents;
  final int quantity;
  final String description;
  final String storageLocation;

  /// The AI's vehicles, to confirm on the compatibility screen.
  final List<CompatibleVehicle> suggestedVehicles;

  /// Vehicles the seller chose from the catalogue.
  final List<ListingFitment> fitments;

  /// From the packaging screen.
  final PartPackaging packaging;
}
