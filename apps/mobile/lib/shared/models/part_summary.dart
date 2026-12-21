import 'package:flutter/widgets.dart';

/// Condition shown on a part card.
///
/// The SRS defines more values (LIKE_NEW, EXCELLENT, GOOD, FAIR, POOR,
/// DAMAGED, FOR_PARTS). They will be added when the backend API is ready.
enum PartCondition { brandNew, used }

/// Short information about a part, used by product cards and lists.
class PartSummary {
  const PartSummary({
    required this.id,
    required this.name,
    required this.vehicle,
    required this.condition,
    required this.priceInCents,
    required this.icon,
    this.imageAsset,
    this.isVerifiedSeller = true,
    this.currencyCode = 'EUR',
  });

  final String id;

  final String name;

  /// Vehicle the part fits, for example "Renault Clio V".
  final String vehicle;

  final PartCondition condition;

  /// Price stored in cents (whole numbers) so money is never rounded wrongly.
  final int priceInCents;

  final String currencyCode;

  final bool isVerifiedSeller;

  /// Product photo. When null, [icon] is shown instead.
  final String? imageAsset;

  final IconData icon;
}
