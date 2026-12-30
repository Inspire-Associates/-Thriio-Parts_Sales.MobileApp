import 'dart:math' show max;

/// "28,5" or "28.5"; null when it isn't a size or weight.
double? parseMeasure(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite && value > 0 ? value : null;
}

/// How the part is packed.
enum PackingOption {
  standard('STANDARD'),
  fragile('FRAGILE'),
  water('WATER_PROTECTION');

  const PackingOption(this.apiName);

  final String apiName;
}

/// The API's limits: more is a typing mistake.
const maxPackageSideCm = 1000.0;
const maxPackageWeightKg = 2000.0;

/// Longest [PartPackaging.notes].
const maxPackagingNotes = 200;

/// The parcel as it will be shipped. Null is still to be filled in.
class PartPackaging {
  const PartPackaging({
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.weightKg,
    this.options = const {PackingOption.standard},
    this.notes = '',
    this.inInches = false,
  });

  /// From a listing of the API, which keeps whole mm and grams.
  factory PartPackaging.fromJson(Map<String, dynamic> json) {
    double? scaled(String key, double unit) =>
        json[key] is num ? (json[key] as num) / unit : null;
    final names = json['packingOptions'] as List? ?? const [];
    return PartPackaging(
      lengthCm: scaled('packageLengthMm', 10),
      widthCm: scaled('packageWidthMm', 10),
      heightCm: scaled('packageHeightMm', 10),
      weightKg: scaled('packageWeightG', 1000),
      options: {
        for (final option in PackingOption.values)
          if (names.contains(option.apiName)) option,
      },
      notes: json['handlingNotes'] as String? ?? '',
    );
  }

  /// What isn't filled in is null, which clears it.
  Map<String, dynamic> toJson() {
    int? scaled(double? value, int unit) =>
        value == null ? null : max(1, (value * unit).round());
    return {
      'packageLengthMm': scaled(lengthCm, 10),
      'packageWidthMm': scaled(widthCm, 10),
      'packageHeightMm': scaled(heightCm, 10),
      'packageWeightG': scaled(weightKg, 1000),
      'packingOptions': [
        for (final option in PackingOption.values)
          if (options.contains(option)) option.apiName,
      ],
      'handlingNotes': notes,
    };
  }

  /// Outside of the parcel. Always in cm, whatever the seller typed.
  final double? lengthCm;
  final double? widthCm;
  final double? heightCm;

  /// Part and packing together.
  final double? weightKg;
  final Set<PackingOption> options;
  final String notes;

  /// The unit the seller chose for the sizes.
  final bool inInches;

  /// The three sizes and the weight are all given: needed to go on sale.
  /// The packing and the notes are not part of it.
  bool get hasParcel =>
      lengthCm != null &&
      widthCm != null &&
      heightCm != null &&
      weightKg != null;
}
