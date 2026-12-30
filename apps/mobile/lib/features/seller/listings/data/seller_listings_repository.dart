import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../common/auth/domain/repositories/auth_repository.dart';
import '../../ai_scan/domain/part_packaging.dart';
import '../domain/seller_listing.dart';

/// A photo to check or send: its bytes and the name it is sent under.
typedef PhotoFile = ({Uint8List bytes, String filename});

/// The signed-in seller's listings: write a draft, add photos, publish.
abstract class SellerListingsRepository {
  /// Newest first.
  Future<List<SellerListing>> list();

  Future<SellerListing> get(String id);

  /// "Add a part": a draft with only its title.
  Future<SellerListing> create(String title);

  /// Drafts only.
  Future<SellerListing> update(String id, ListingChanges changes);

  /// JPEG, PNG or WebP; it goes after the others.
  Future<SellerListing> addPhoto(
    String id,
    Uint8List bytes, {
    required String filename,
  });

  /// Checks photos before they are listed; nothing is stored. One list of
  /// issue codes per photo, in order; an empty list means it passed.
  Future<List<List<String>>> checkPhotoQuality(List<PhotoFile> photos);

  /// The next one becomes the cover if this was it.
  Future<SellerListing> removePhoto(String id, String photoId);

  Future<SellerListing> publish(String id);

  /// Back to a draft, to change it.
  Future<SellerListing> unpublish(String id);

  /// Off sale for good.
  Future<SellerListing> archive(String id);
}

/// The API's listing errors, with what a draft still lacks.
ListingFailure listingFailureOf(AuthFailure failure) {
  final reason = switch (failure.code) {
    'LISTING_NOT_EDITABLE' => ListingFailureReason.notEditable,
    'LISTING_INCOMPLETE' => ListingFailureReason.incomplete,
    'SELLER_NOT_VERIFIED' => ListingFailureReason.notVerified,
    'TOO_MANY_PHOTOS' => ListingFailureReason.tooManyPhotos,
    'INVALID_IMAGE' || 'FILE_TOO_LARGE' => ListingFailureReason.invalidImage,
    'INVALID_STATUS' => ListingFailureReason.wrongStatus,
    'CATALOGUE_ITEM_UNAVAILABLE' => ListingFailureReason.catalogueUnavailable,
    _ when failure.reason == AuthFailureReason.sessionExpired =>
      ListingFailureReason.sessionExpired,
    _ => ListingFailureReason.network,
  };
  return ListingFailure(reason);
}

class HttpSellerListingsRepository implements SellerListingsRepository {
  HttpSellerListingsRepository(this._auth);

  final HttpAuthRepository _auth;

  static const _base = '/sellers/me/listings';

  static String _one(String id) => '$_base/${Uri.encodeComponent(id)}';

  /// Sent in groups, one after the other: a listing may have more photos than
  /// the API checks at once.
  @override
  Future<List<List<String>>> checkPhotoQuality(List<PhotoFile> photos) async =>
      [
        for (var i = 0; i < photos.length; i += maxPhotosPerQualityCheck)
          ...await _checkPhotoGroup(
            photos.skip(i).take(maxPhotosPerQualityCheck).toList(),
          ),
      ];

  Future<List<List<String>>> _checkPhotoGroup(List<PhotoFile> photos) async {
    try {
      final body = await _auth.authorized(
        'POST',
        '$_base/photo-quality-check',
        // Built per attempt: a FormData can only be sent once.
        () => FormData.fromMap({
          'files': [
            for (final photo in photos)
              MultipartFile.fromBytes(photo.bytes, filename: photo.filename),
          ],
        }),
      );
      final results = List<List<String>?>.filled(photos.length, null);
      for (final row in body['results'] as List? ?? const []) {
        if (row is! Map<String, dynamic>) continue;
        final index = row['index'];
        if (index is! int || index < 0 || index >= photos.length) continue;
        results[index] = [
          for (final code in row['issues'] as List? ?? const [])
            if (code is String) code,
        ];
      }
      // A photo without an answer must never count as passed.
      if (results.contains(null)) {
        throw const ListingFailure(ListingFailureReason.network);
      }
      return [for (final result in results) result!];
    } on AuthFailure catch (failure) {
      throw listingFailureOf(failure);
    }
  }

  Future<SellerListing> _call(
    String method,
    String path, [
    Object? body,
  ]) async {
    try {
      return SellerListing.fromJson(await _auth.authorized(method, path, body));
    } on AuthFailure catch (failure) {
      throw listingFailureOf(failure);
    }
  }

  @override
  Future<List<SellerListing>> list() async {
    try {
      final rows = await _auth.authorizedList('GET', _base);
      return [
        for (final row in rows)
          if (row is Map<String, dynamic>) SellerListing.fromJson(row),
      ];
    } on AuthFailure catch (failure) {
      throw listingFailureOf(failure);
    }
  }

  @override
  Future<SellerListing> get(String id) => _call('GET', _one(id));

  @override
  Future<SellerListing> create(String title) =>
      _call('POST', _base, {'title': title});

  @override
  Future<SellerListing> update(String id, ListingChanges changes) =>
      _call('PATCH', _one(id), changes.toJson());

  @override
  Future<SellerListing> addPhoto(
    String id,
    Uint8List bytes, {
    required String filename,
  }) => _call(
    'POST',
    '${_one(id)}/photos',
    // Built per attempt: a FormData can only be sent once.
    () => FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    }),
  );

  @override
  Future<SellerListing> removePhoto(String id, String photoId) =>
      _call('DELETE', '${_one(id)}/photos/${Uri.encodeComponent(photoId)}');

  @override
  Future<SellerListing> publish(String id) =>
      _call('POST', '${_one(id)}/publish');

  @override
  Future<SellerListing> unpublish(String id) =>
      _call('POST', '${_one(id)}/unpublish');

  @override
  Future<SellerListing> archive(String id) =>
      _call('POST', '${_one(id)}/archive');
}

/// Kept in memory, for running the app without the API. Starts with a few
/// sample listings; publishing works as for a verified seller.
class FakeSellerListingsRepository implements SellerListingsRepository {
  @override
  Future<List<List<String>>> checkPhotoQuality(List<PhotoFile> photos) async =>
      photos.map((_) => const <String>[]).toList();

  FakeSellerListingsRepository({
    List<SellerListing>? listings,
    this.delay = const Duration(milliseconds: 250),
    this.verified = true,
  }) : _listings = listings ?? sampleListings();

  final List<SellerListing> _listings;
  final Duration delay;
  final bool verified;
  var _nextId = 1;

  static List<SellerListing> sampleListings() => [
    const SellerListing(
      id: 'sample-oil-filter',
      title: 'Filtre à huile Toyota Corolla',
      status: ListingStatus.published,
      description: 'Filtre neuf, jamais monté, dans sa boîte d’origine.',
      categoryId: 'cat-oil-filters',
      priceCents: 1890,
      condition: ListingCondition.brandNew,
      oemNumber: '90915-YZZE1',
      brand: 'Toyota',
      deliveryDaysMin: 2,
      deliveryDaysMax: 4,
      quantity: 12,
      fitments: [
        ListingFitment(
          modelId: 'model-corolla',
          makeId: 'make-toyota',
          makeName: 'Toyota',
          modelName: 'Corolla',
          yearFrom: 2019,
        ),
      ],
      photos: [
        ListingPhoto(
          id: 'photo-oil-filter',
          asset: 'assets/images/my_inventory/oil_filter.png',
        ),
      ],
    ),
    const SellerListing(
      id: 'sample-alternator',
      title: 'Alternateur Peugeot 208',
      status: ListingStatus.draft,
      description: 'Alternateur testé, démonté d’une 208 de 2016.',
      categoryId: 'cat-alternators',
      priceCents: 12900,
      condition: ListingCondition.used,
      brand: 'Valeo',
      oemNumber: '9807946980',
      fitments: [
        ListingFitment(
          modelId: 'model-208',
          makeId: 'make-peugeot',
          makeName: 'Peugeot',
          modelName: '208',
          yearFrom: 2012,
          yearTo: 2019,
        ),
      ],
      photos: [
        ListingPhoto(
          id: 'photo-alternator',
          asset: 'assets/images/search_results/alternator_assembly.png',
        ),
      ],
      packaging: PartPackaging(
        lengthCm: 56,
        widthCm: 28,
        heightCm: 25,
        weightKg: 4.8,
        options: {PackingOption.standard},
      ),
    ),
    const SellerListing(
      id: 'sample-side-mirror',
      title: 'Rétroviseur droit Suzuki Swift',
      status: ListingStatus.draft,
      priceCents: 12500,
      condition: ListingCondition.used,
      brand: 'Suzuki',
      oemNumber: '84701M55R00',
      photos: [
        ListingPhoto(
          id: 'photo-side-mirror',
          asset: 'assets/images/my_inventory/side_mirror.png',
        ),
      ],
    ),
    const SellerListing(
      id: 'sample-air-filter',
      title: 'Filtre à air Honda Vezel',
      status: ListingStatus.published,
      description: 'Filtre à air neuf, dans son emballage d’origine.',
      categoryId: 'cat-air-filters',
      priceCents: 3250,
      condition: ListingCondition.brandNew,
      brand: 'Honda',
      oemNumber: '17220-5AA-A00',
      quantity: 8,
      photos: [
        ListingPhoto(
          id: 'photo-air-filter',
          asset: 'assets/images/my_inventory/air_filter.png',
        ),
      ],
    ),
    SellerListing(
      id: 'sample-headlight',
      title: 'Phare avant gauche Renault Clio',
      status: ListingStatus.sold,
      description: 'Phare d’origine en bon état, optique claire.',
      categoryId: 'cat-headlights',
      priceCents: 8500,
      condition: ListingCondition.used,
      brand: 'Valeo',
      oemNumber: '260605729R',
      updatedAt: DateTime(2026, 11, 28),
      fitments: const [
        ListingFitment(
          modelId: 'model-clio',
          makeId: 'make-renault',
          makeName: 'Renault',
          modelName: 'Clio',
          yearFrom: 2012,
          yearTo: 2019,
        ),
      ],
      photos: const [
        ListingPhoto(
          id: 'photo-headlight',
          asset: 'assets/images/my_inventory/headlight.png',
        ),
      ],
    ),
    SellerListing(
      id: 'sample-spark-plug',
      title: 'Bougies d’allumage (lot de 4)',
      status: ListingStatus.sold,
      description: 'Quatre bougies neuves, dans leur boîte.',
      priceCents: 8600,
      condition: ListingCondition.brandNew,
      brand: 'Toyota',
      oemNumber: '90919-01247',
      updatedAt: DateTime(2026, 11, 28),
      photos: const [
        ListingPhoto(
          id: 'photo-spark-plug',
          asset: 'assets/images/my_inventory/spark_plug.png',
        ),
      ],
    ),
  ];

  Future<void> _wait() =>
      delay == Duration.zero ? Future.value() : Future.delayed(delay);

  int _index(String id) {
    final index = _listings.indexWhere((listing) => listing.id == id);
    if (index < 0) throw const ListingFailure(ListingFailureReason.network);
    return index;
  }

  SellerListing _draft(String id) {
    final listing = _listings[_index(id)];
    if (!listing.isDraft) {
      throw const ListingFailure(ListingFailureReason.notEditable);
    }
    return listing;
  }

  SellerListing _put(SellerListing listing) {
    _listings[_index(listing.id)] = listing.copyWith(updatedAt: DateTime.now());
    return _listings[_index(listing.id)];
  }

  @override
  Future<List<SellerListing>> list() async {
    await _wait();
    return List.unmodifiable(_listings);
  }

  @override
  Future<SellerListing> get(String id) async {
    await _wait();
    return _listings[_index(id)];
  }

  @override
  Future<SellerListing> create(String title) async {
    await _wait();
    final listing = SellerListing(
      id: 'draft-${_nextId++}',
      title: title.trim(),
      status: ListingStatus.draft,
      updatedAt: DateTime.now(),
    );
    _listings.insert(0, listing);
    return listing;
  }

  @override
  Future<SellerListing> update(String id, ListingChanges changes) async {
    await _wait();
    final listing = _draft(id);
    return _put(
      listing.copyWith(
        title: changes.title,
        description: changes.description,
        categoryId: changes.categoryId == null
            ? null
            : () => changes.categoryId,
        priceCents: changes.priceCents == null
            ? null
            : () => changes.priceCents,
        condition: changes.condition == null ? null : () => changes.condition,
        oemNumber: changes.oemNumber == null
            ? null
            : () => changes.oemNumber!.isEmpty ? null : changes.oemNumber,
        brand: changes.brand == null
            ? null
            : () => changes.brand!.isEmpty ? null : changes.brand,
        storageLocation: changes.storageLocation == null
            ? null
            : () => changes.storageLocation!.isEmpty
                  ? null
                  : changes.storageLocation,
        packaging: changes.packaging,
        deliveryDaysMin: changes.clearDeliveryDays
            ? () => null
            : changes.deliveryDaysMin == null
            ? null
            : () => changes.deliveryDaysMin,
        deliveryDaysMax: changes.clearDeliveryDays
            ? () => null
            : changes.deliveryDaysMax == null
            ? null
            : () => changes.deliveryDaysMax,
        quantity: changes.quantity,
        fitments: changes.fitments?.toSet().toList(),
      ),
    );
  }

  @override
  Future<SellerListing> addPhoto(
    String id,
    Uint8List bytes, {
    required String filename,
  }) async {
    await _wait();
    final listing = _draft(id);
    if (listing.photos.length >= maxListingPhotos) {
      throw const ListingFailure(ListingFailureReason.tooManyPhotos);
    }
    return _put(
      listing.copyWith(
        photos: [
          ...listing.photos,
          ListingPhoto(id: 'photo-${_nextId++}', bytes: bytes),
        ],
      ),
    );
  }

  @override
  Future<SellerListing> removePhoto(String id, String photoId) async {
    await _wait();
    final listing = _draft(id);
    return _put(
      listing.copyWith(
        photos: [
          for (final photo in listing.photos)
            if (photo.id != photoId) photo,
        ],
      ),
    );
  }

  @override
  Future<SellerListing> publish(String id) async {
    await _wait();
    final listing = _listings[_index(id)];
    if (!listing.isDraft) {
      throw const ListingFailure(ListingFailureReason.wrongStatus);
    }
    if (!verified) throw const ListingFailure(ListingFailureReason.notVerified);
    if (listing.missing.isNotEmpty) {
      throw ListingFailure(
        ListingFailureReason.incomplete,
        missing: listing.missing,
      );
    }
    return _put(listing.copyWith(status: ListingStatus.published));
  }

  @override
  Future<SellerListing> unpublish(String id) async {
    await _wait();
    final listing = _listings[_index(id)];
    if (listing.status != ListingStatus.published) {
      throw const ListingFailure(ListingFailureReason.wrongStatus);
    }
    return _put(listing.copyWith(status: ListingStatus.draft));
  }

  @override
  Future<SellerListing> archive(String id) async {
    await _wait();
    final listing = _listings[_index(id)];
    if (const {
      ListingStatus.archived,
      ListingStatus.reserved,
      ListingStatus.sold,
    }.contains(listing.status)) {
      throw const ListingFailure(ListingFailureReason.wrongStatus);
    }
    return _put(listing.copyWith(status: ListingStatus.archived));
  }
}
