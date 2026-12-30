import 'listing_catalogue.dart';
import '../../ai_scan/domain/part_packaging.dart';

import 'dart:typed_data';

/// Where a listing stands. A listing is one physical part: once sold it
/// stays sold.
enum ListingStatus {
  /// Being written; only drafts can be changed.
  draft('DRAFT'),

  /// On sale: buyers can find and buy it.
  published('PUBLISHED'),

  /// A buyer is paying for it.
  reserved('RESERVED'),
  sold('SOLD'),

  /// Taken off sale for good.
  archived('ARCHIVED');

  const ListingStatus(this.apiName);

  final String apiName;

  static ListingStatus fromApi(Object? value) => ListingStatus.values
      .firstWhere((status) => status.apiName == value, orElse: () => draft);
}

enum ListingCondition {
  brandNew('NEW'),
  used('USED'),
  refurbished('REFURBISHED');

  const ListingCondition(this.apiName);

  final String apiName;

  static ListingCondition? fromApi(Object? value) {
    for (final condition in values) {
      if (condition.apiName == value) return condition;
    }
    return null;
  }
}

/// What a draft needs before it can go on sale; the API checks the same.
enum ListingField {
  title,
  description,
  category,
  price,
  condition,
  brand,
  oemNumber,
  fitment,
  photos,

  /// The parcel's three sizes and weight.
  packaging,
}

/// Shortest title and description the API accepts for publishing.
const int minListingTitleLength = 5;
const int minListingDescriptionLength = 20;

/// Longest description the form takes.
const int maxListingDescriptionLength = 5000;

/// Longest storage place, e.g. "1st floor - left shelf B2". Matches the API.
const int maxListingStorageLength = 80;

/// Photos per listing, the API's limit.
const int maxListingPhotos = 10;

/// Photos per quality check request, the API's limit.
const int maxPhotosPerQualityCheck = 5;

/// Most units in stock of one listing, the API's limit.
const int maxListingQuantity = 9999;

/// Delivery estimates stop here (working days).
const int maxDeliveryDays = 60;

/// What is missing before publishing, from the values as they are now.
Set<ListingField> missingForPublish({
  required String title,
  required String description,
  required String? categoryId,
  required int? priceCents,
  required ListingCondition? condition,
  required String? brand,
  required String? oemNumber,
  required int fitmentCount,
  required int photoCount,
  required bool hasParcel,
}) => {
  if (title.trim().length < minListingTitleLength) ListingField.title,
  if (description.trim().length < minListingDescriptionLength)
    ListingField.description,
  if (categoryId == null) ListingField.category,
  if (priceCents == null || priceCents <= 0) ListingField.price,
  if (condition == null) ListingField.condition,
  if ((brand ?? '').trim().isEmpty) ListingField.brand,
  if ((oemNumber ?? '').trim().isEmpty) ListingField.oemNumber,
  if (fitmentCount == 0) ListingField.fitment,
  if (photoCount == 0) ListingField.photos,
  if (!hasParcel) ListingField.packaging,
};

class ListingPhoto {
  const ListingPhoto({required this.id, this.url, this.asset, this.bytes});

  factory ListingPhoto.fromJson(Map<String, dynamic> json) =>
      ListingPhoto(id: json['id'] as String, url: json['url'] as String?);

  final String id;

  /// From the API (absolute, or a path on the API).
  final String? url;

  /// Sample data only.
  final String? asset;

  /// Picked on this phone, when there is no API to send it to.
  final Uint8List? bytes;
}

/// A vehicle model the part fits.
class ListingFitment {
  const ListingFitment({
    required this.modelId,
    required this.makeId,
    required this.makeName,
    required this.modelName,
    this.generation,
    this.yearFrom,
    this.yearTo,
  });

  factory ListingFitment.fromJson(Map<String, dynamic> json) => ListingFitment(
    modelId: json['modelId'] as String,
    makeId: json['makeId'] as String? ?? '',
    makeName: json['makeName'] as String? ?? '',
    modelName: json['modelName'] as String? ?? '',
    generation: json['generation'] as String?,
    yearFrom: (json['yearFrom'] as num?)?.toInt(),
    yearTo: (json['yearTo'] as num?)?.toInt(),
  );

  factory ListingFitment.of(VehicleMakeOption make, VehicleModelOption model) =>
      ListingFitment(
        modelId: model.id,
        makeId: make.id,
        makeName: make.name,
        modelName: model.name,
        generation: model.generation,
        yearFrom: model.yearFrom,
        yearTo: model.yearTo,
      );

  final String modelId;
  final String makeId;
  final String makeName;
  final String modelName;

  /// "IV", "E90"; null when the name had only one generation.
  final String? generation;
  final int? yearFrom;
  final int? yearTo;

  /// "2012–2019", "2020–", or empty.
  String get years => switch ((yearFrom, yearTo)) {
    (final int from, final int to) => from == to ? '$from' : '$from–$to',
    (final int from, null) => '$from–',
    _ => '',
  };

  /// "Renault Clio IV (2012–2020)"
  String get label {
    final name = '$makeName $modelName ${generation ?? ''}'.trim();
    return years.isEmpty ? name : '$name ($years)';
  }

  @override
  bool operator ==(Object other) =>
      other is ListingFitment && other.modelId == modelId;

  @override
  int get hashCode => modelId.hashCode;
}

/// One of the seller's own listings, as the seller sees it.
class SellerListing {
  const SellerListing({
    required this.id,
    required this.title,
    required this.status,
    this.description = '',
    this.categoryId,
    this.priceCents,
    this.currency = 'EUR',
    this.condition,
    this.oemNumber,
    this.brand,
    this.storageLocation,
    this.packaging = const PartPackaging(options: {}),
    this.deliveryDaysMin,
    this.deliveryDaysMax,
    this.quantity = 1,
    this.fitments = const [],
    this.photos = const [],
    this.updatedAt,
  });

  factory SellerListing.fromJson(Map<String, dynamic> json) {
    final fitments = [
      for (final fitment in json['fitments'] as List? ?? const [])
        if (fitment is Map<String, dynamic>) ListingFitment.fromJson(fitment),
    ];
    return SellerListing(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      status: ListingStatus.fromApi(json['status']),
      description: json['description'] as String? ?? '',
      categoryId: json['categoryId'] as String?,
      priceCents: (json['priceCents'] as num?)?.toInt(),
      currency: json['currency'] as String? ?? 'EUR',
      condition: ListingCondition.fromApi(json['condition']),
      oemNumber: json['oemNumber'] as String?,
      brand: json['brand'] as String?,
      storageLocation: json['storageLocation'] as String?,
      packaging: PartPackaging.fromJson(json),
      deliveryDaysMin: (json['deliveryDaysMin'] as num?)?.toInt(),
      deliveryDaysMax: (json['deliveryDaysMax'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      // Older API answers carry the model ids only.
      fitments: fitments.isNotEmpty
          ? fitments
          : [
              for (final id in json['fitmentModelIds'] as List? ?? const [])
                if (id is String)
                  ListingFitment(
                    modelId: id,
                    makeId: '',
                    makeName: '',
                    modelName: id,
                  ),
            ],
      photos: [
        for (final photo in json['photos'] as List? ?? const [])
          if (photo is Map<String, dynamic>) ListingPhoto.fromJson(photo),
      ],
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  final String id;
  final String title;
  final ListingStatus status;
  final String description;
  final String? categoryId;
  final int? priceCents;
  final String currency;
  final ListingCondition? condition;
  final String? oemNumber;
  final String? brand;

  /// Where the seller keeps the part, free text ("1st floor - left shelf B2").
  final String? storageLocation;

  /// The parcel. Only the seller sees it.
  final PartPackaging packaging;
  final int? deliveryDaysMin;
  final int? deliveryDaysMax;

  /// Units in stock that can still be bought.
  final int quantity;
  final List<ListingFitment> fitments;

  /// In order; the first is the cover.
  final List<ListingPhoto> photos;
  final DateTime? updatedAt;

  ListingPhoto? get cover => photos.isEmpty ? null : photos.first;

  bool get isDraft => status == ListingStatus.draft;

  Set<ListingField> get missing => missingForPublish(
    title: title,
    description: description,
    categoryId: categoryId,
    priceCents: priceCents,
    condition: condition,
    brand: brand,
    oemNumber: oemNumber,
    fitmentCount: fitments.length,
    photoCount: photos.length,
    hasParcel: packaging.hasParcel,
  );

  SellerListing copyWith({
    String? title,
    ListingStatus? status,
    String? description,
    String? Function()? categoryId,
    int? Function()? priceCents,
    ListingCondition? Function()? condition,
    String? Function()? oemNumber,
    String? Function()? brand,
    String? Function()? storageLocation,
    PartPackaging? packaging,
    int? Function()? deliveryDaysMin,
    int? Function()? deliveryDaysMax,
    int? quantity,
    List<ListingFitment>? fitments,
    List<ListingPhoto>? photos,
    DateTime? updatedAt,
  }) => SellerListing(
    id: id,
    title: title ?? this.title,
    status: status ?? this.status,
    description: description ?? this.description,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    priceCents: priceCents == null ? this.priceCents : priceCents(),
    currency: currency,
    condition: condition == null ? this.condition : condition(),
    oemNumber: oemNumber == null ? this.oemNumber : oemNumber(),
    brand: brand == null ? this.brand : brand(),
    storageLocation: storageLocation == null
        ? this.storageLocation
        : storageLocation(),
    packaging: packaging ?? this.packaging,
    deliveryDaysMin: deliveryDaysMin == null
        ? this.deliveryDaysMin
        : deliveryDaysMin(),
    deliveryDaysMax: deliveryDaysMax == null
        ? this.deliveryDaysMax
        : deliveryDaysMax(),
    quantity: quantity ?? this.quantity,
    fitments: fitments ?? this.fitments,
    photos: photos ?? this.photos,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// What a save changes; fields left null stay as they are. An empty
/// [oemNumber] or [brand] clears it, as does [clearDeliveryDays].
class ListingChanges {
  const ListingChanges({
    this.title,
    this.description,
    this.categoryId,
    this.priceCents,
    this.condition,
    this.oemNumber,
    this.brand,
    this.storageLocation,
    this.packaging,
    this.deliveryDaysMin,
    this.deliveryDaysMax,
    this.clearDeliveryDays = false,
    this.quantity,
    this.fitments,
  });

  final String? title;
  final String? description;
  final String? categoryId;
  final int? priceCents;
  final ListingCondition? condition;
  final String? oemNumber;
  final String? brand;

  /// Empty string clears it.
  final String? storageLocation;
  final PartPackaging? packaging;
  final int? deliveryDaysMin;
  final int? deliveryDaysMax;
  final bool clearDeliveryDays;

  /// Units in stock, 1 to [maxListingQuantity].
  final int? quantity;

  /// Replaces the whole list; the API needs only their ids.
  final List<ListingFitment>? fitments;

  bool get isEmpty => toJson().isEmpty;

  Map<String, dynamic> toJson() => {
    'title': ?title,
    'description': ?description,
    'categoryId': ?categoryId,
    'priceCents': ?priceCents,
    'condition': ?condition?.apiName,
    'oemNumber': ?oemNumber,
    'brand': ?brand,
    'storageLocation': ?storageLocation,
    ...?packaging?.toJson(),
    if (clearDeliveryDays) ...{
      'deliveryDaysMin': null,
      'deliveryDaysMax': null,
    } else ...{
      'deliveryDaysMin': ?deliveryDaysMin,
      'deliveryDaysMax': ?deliveryDaysMax,
    },
    'quantity': ?quantity,
    'fitmentModelIds': ?fitments?.map((fitment) => fitment.modelId).toList(),
  };
}

enum ListingFailureReason {
  /// Only a draft can be changed.
  notEditable,

  /// Something required is missing; see [ListingFailure.missing].
  incomplete,

  /// Publishing waits for the seller account to be verified.
  notVerified,
  tooManyPhotos,

  /// Not a JPEG, PNG or WebP image, or over 8 MB.
  invalidImage,

  /// The listing moved on meanwhile (another tap, an order).
  wrongStatus,

  /// A category or vehicle was switched off in the catalogue.
  catalogueUnavailable,
  sessionExpired,
  network,
}

class ListingFailure implements Exception {
  const ListingFailure(this.reason, {this.missing = const {}});

  final ListingFailureReason reason;
  final Set<ListingField> missing;

  @override
  String toString() => 'ListingFailure($reason)';
}
