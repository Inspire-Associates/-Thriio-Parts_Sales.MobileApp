import 'package:dio/dio.dart';

import '../../../../shared/models/part_summary.dart';

/// A vehicle the seller says the part fits.
class PartFitment {
  const PartFitment({
    required this.make,
    required this.model,
    required this.yearFrom,
    this.generation,
    this.yearTo,
  });

  factory PartFitment.fromJson(Map<String, dynamic> json) => PartFitment(
    make: json['make'] as String,
    model: json['model'] as String,
    generation: json['generation'] as String?,
    yearFrom: (json['yearFrom'] as num).toInt(),
    yearTo: (json['yearTo'] as num?)?.toInt(),
  );

  final String make;
  final String model;

  /// "IV", "E90"; null when the name had only one generation.
  final String? generation;
  final int yearFrom;

  /// Null: still made.
  final int? yearTo;

  String get name => [make, model, ?generation].join(' ');
}

/// Everything the part page shows.
class PartDetails {
  const PartDetails({
    required this.summary,
    this.description = '',
    this.photoUrls = const [],
    this.fitments = const [],
    this.categoryNameEn,
    this.categoryNameFr,
    this.sellerCountry,
    this.publishedAt,
  });

  /// `GET /listings/:id`.
  factory PartDetails.fromApi(Map<String, dynamic> json) {
    final photos = [
      for (final photo in json['photos'] as List? ?? const [])
        if (photo is Map && photo['url'] is String) photo['url'] as String,
    ];
    final seller = json['seller'] as Map<String, dynamic>? ?? const {};
    final category = json['category'] as Map<String, dynamic>?;
    final vehicles = [
      for (final vehicle in json['vehicles'] as List? ?? const [])
        PartFitment.fromJson(vehicle as Map<String, dynamic>),
    ];
    return PartDetails(
      summary: PartSummary(
        id: json['id'] as String,
        name: json['title'] as String,
        // Several generations of one model: its name once.
        vehicle: {for (final v in vehicles) '${v.make} ${v.model}'}.join(', '),
        condition: PartCondition.fromApi(json['condition']),
        priceInCents: (json['priceCents'] as num?)?.toInt() ?? 0,
        currencyCode: json['currency'] as String? ?? 'EUR',
        imageUrl: photos.firstOrNull,
        sellerName: seller['businessName'] as String?,
        oemNumber: json['oemNumber'] as String?,
        brand: json['brand'] as String?,
        deliveryDaysMin: (json['deliveryDaysMin'] as num?)?.toInt(),
        deliveryDaysMax: (json['deliveryDaysMax'] as num?)?.toInt(),
        sellerRating: switch (seller['rating']) {
          {'average': final num average} => average.toDouble(),
          _ => null,
        },
        sellerReviewCount: switch (seller['rating']) {
          {'count': final num count} => count.toInt(),
          _ => 0,
        },
      ),
      description: json['description'] as String? ?? '',
      photoUrls: photos,
      fitments: vehicles,
      categoryNameEn: category?['nameEn'] as String?,
      categoryNameFr: category?['nameFr'] as String?,
      sellerCountry: seller['country'] as String?,
      publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? ''),
    );
  }

  /// A part known only by its card (samples, offline).
  factory PartDetails.fromSummary(PartSummary part) =>
      PartDetails(summary: part);

  final PartSummary summary;
  final String description;
  final List<String> photoUrls;
  final List<PartFitment> fitments;
  final String? categoryNameEn;
  final String? categoryNameFr;

  /// ISO code, e.g. FR.
  final String? sellerCountry;
  final DateTime? publishedAt;
}

/// The part is not on sale (any more), or never was.
class PartNotFound implements Exception {
  const PartNotFound();
}

abstract interface class PartDetailsRepository {
  /// Throws [PartNotFound], or another error for network problems.
  Future<PartDetails> fetch(String id);
}

/// `GET /listings/:id` on the Thriio API (public, no sign-in).
class HttpPartDetailsRepository implements PartDetailsRepository {
  HttpPartDetailsRepository(this._dio);

  final Dio _dio;

  @override
  Future<PartDetails> fetch(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/listings/${Uri.encodeComponent(id)}',
      );
      return PartDetails.fromApi(response.data ?? const {});
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const PartNotFound();
      rethrow;
    }
  }
}

/// Offline stand-in and for tests: the parts the phone already knows.
class FakePartDetailsRepository implements PartDetailsRepository {
  FakePartDetailsRepository(this.lookup);

  final PartSummary? Function(String id) lookup;

  @override
  Future<PartDetails> fetch(String id) async {
    final part = lookup(id);
    if (part == null) throw const PartNotFound();
    return PartDetails.fromSummary(part);
  }
}
