import 'package:flutter/material.dart';

/// Condition shown on a part card.
///
/// The SRS defines more values (LIKE_NEW, EXCELLENT, GOOD, FAIR, POOR,
/// DAMAGED, FOR_PARTS). They will be added when the backend has them.
enum PartCondition {
  brandNew,
  used,
  refurbished;

  /// The API's `NEW` / `USED` / `REFURBISHED`; anything else is used.
  static PartCondition fromApi(Object? value) => switch (value) {
    'NEW' => brandNew,
    'REFURBISHED' => refurbished,
    _ => used,
  };

  /// The API's name for it.
  String get apiName => switch (this) {
    brandNew => 'NEW',
    used => 'USED',
    refurbished => 'REFURBISHED',
  };
}

/// Short information about a part, used by product cards and lists.
class PartSummary {
  const PartSummary({
    required this.id,
    required this.name,
    required this.vehicle,
    required this.condition,
    required this.priceInCents,
    this.icon = Icons.settings_suggest_outlined,
    this.imageAsset,
    this.imageUrl,
    this.sellerName,
    this.oemNumber,
    this.brand,
    this.deliveryDaysMin,
    this.deliveryDaysMax,
    this.sellerRating,
    this.sellerReviewCount = 0,
    this.isVerifiedSeller = true,
    this.currencyCode = 'EUR',
  });

  /// A search result of the API (`GET /search/listings`). Only verified
  /// sellers' parts are ever returned.
  factory PartSummary.fromApi(Map<String, dynamic> json) => PartSummary(
    id: json['id'] as String,
    name: json['title'] as String,
    vehicle: json['vehicle'] as String? ?? '',
    condition: PartCondition.fromApi(json['condition']),
    priceInCents: (json['priceCents'] as num?)?.toInt() ?? 0,
    currencyCode: json['currency'] as String? ?? 'EUR',
    imageUrl: json['coverPhotoUrl'] as String?,
    sellerName: json['sellerName'] as String?,
    oemNumber: json['oemNumber'] as String?,
    brand: json['brand'] as String?,
    deliveryDaysMin: (json['deliveryDaysMin'] as num?)?.toInt(),
    deliveryDaysMax: (json['deliveryDaysMax'] as num?)?.toInt(),
    sellerRating: switch (json['sellerRating']) {
      {'average': final num average} => average.toDouble(),
      _ => null,
    },
    sellerReviewCount: switch (json['sellerRating']) {
      {'count': final num count} => count.toInt(),
      _ => 0,
    },
  );

  /// As kept on the phone (see [toJson]); null if it isn't one.
  static PartSummary? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final price = json['priceInCents'];
    if (id is! String || name is! String || price is! int) return null;
    return PartSummary(
      id: id,
      name: name,
      vehicle: json['vehicle'] as String? ?? '',
      condition:
          PartCondition.values.asNameMap()[json['condition']] ??
          PartCondition.used,
      priceInCents: price,
      currencyCode: json['currencyCode'] as String? ?? 'EUR',
      imageUrl: json['imageUrl'] as String?,
      sellerName: json['sellerName'] as String?,
      oemNumber: json['oemNumber'] as String?,
      brand: json['brand'] as String?,
      deliveryDaysMin: json['deliveryDaysMin'] as int?,
      deliveryDaysMax: json['deliveryDaysMax'] as int?,
      sellerRating: (json['sellerRating'] as num?)?.toDouble(),
      sellerReviewCount: json['sellerReviewCount'] as int? ?? 0,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'vehicle': vehicle,
    'condition': condition.name,
    'priceInCents': priceInCents,
    'currencyCode': currencyCode,
    'imageUrl': imageUrl,
    'sellerName': sellerName,
    'oemNumber': oemNumber,
    'brand': brand,
    'deliveryDaysMin': deliveryDaysMin,
    'deliveryDaysMax': deliveryDaysMax,
    'sellerRating': sellerRating,
    'sellerReviewCount': sellerReviewCount,
  };

  final String id;

  final String name;

  /// Vehicles the part fits, for example "Renault Clio, Peugeot 208 +1".
  final String vehicle;

  final PartCondition condition;

  /// Price stored in cents (whole numbers) so money is never rounded wrongly.
  final int priceInCents;

  final String currencyCode;

  final bool isVerifiedSeller;

  /// Photo shipped with the app (samples).
  final String? imageAsset;

  /// Photo from the API: absolute, or a path on the API (see
  /// resolveMediaUrl).
  final String? imageUrl;

  /// Shown when there is no photo.
  final IconData icon;

  final String? sellerName;

  /// Manufacturer part number, as the seller wrote it.
  final String? oemNumber;

  /// Maker of the part ("Valeo").
  final String? brand;

  /// Working days to deliver, e.g. 2 to 4; null when the seller gave none.
  final int? deliveryDaysMin;
  final int? deliveryDaysMax;

  /// The seller's average stars, 1 to 5; null before their first review.
  final double? sellerRating;
  final int sellerReviewCount;
}
