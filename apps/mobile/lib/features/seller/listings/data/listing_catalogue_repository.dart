import 'package:dio/dio.dart';

import '../domain/listing_catalogue.dart';
import '../domain/seller_listing.dart';

/// Part categories and vehicles to describe a listing with. Public data:
/// no sign-in needed.
abstract class ListingCatalogueRepository {
  /// Most bought first; sub-categories carry their parent.
  Future<List<CatalogueCategory>> categories();

  /// A to Z.
  Future<List<VehicleMakeOption>> makes();

  /// A to Z, then oldest first.
  Future<List<VehicleModelOption>> models(String makeId);
}

class HttpListingCatalogueRepository implements ListingCatalogueRepository {
  HttpListingCatalogueRepository(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> _rows(String path) async {
    try {
      final response = await _dio.get<Object?>(path);
      final data = response.data;
      return [
        if (data is List)
          for (final row in data)
            if (row is Map<String, dynamic>) row,
      ];
    } on DioException {
      throw const ListingFailure(ListingFailureReason.network);
    }
  }

  @override
  Future<List<CatalogueCategory>> categories() async => [
    for (final row in await _rows('/catalogue/categories'))
      CatalogueCategory.fromJson(row),
  ];

  @override
  Future<List<VehicleMakeOption>> makes() async => [
    for (final row in await _rows('/catalogue/makes'))
      VehicleMakeOption.fromJson(row),
  ];

  @override
  Future<List<VehicleModelOption>> models(String makeId) async => [
    for (final row in await _rows(
      '/catalogue/makes/${Uri.encodeComponent(makeId)}/models',
    ))
      VehicleModelOption.fromJson(row),
  ];
}

/// A small catalogue for running the app without the API.
class FakeListingCatalogueRepository implements ListingCatalogueRepository {
  const FakeListingCatalogueRepository();

  static const List<CatalogueCategory> sampleCategories = [
    CatalogueCategory(
      id: 'cat-filters',
      slug: 'filters',
      nameEn: 'Filters',
      nameFr: 'Filtres',
    ),
    CatalogueCategory(
      id: 'cat-oil-filters',
      slug: 'oil_filters',
      nameEn: 'Oil filters',
      nameFr: 'Filtres à huile',
      parentId: 'cat-filters',
    ),
    CatalogueCategory(
      id: 'cat-air-filters',
      slug: 'air_filters',
      nameEn: 'Air filters',
      nameFr: 'Filtres à air',
      parentId: 'cat-filters',
    ),
    CatalogueCategory(
      id: 'cat-electrical',
      slug: 'electrical',
      nameEn: 'Electrical',
      nameFr: 'Électricité',
    ),
    CatalogueCategory(
      id: 'cat-alternators',
      slug: 'alternators',
      nameEn: 'Alternators',
      nameFr: 'Alternateurs',
      parentId: 'cat-electrical',
    ),
    CatalogueCategory(
      id: 'cat-batteries',
      slug: 'batteries',
      nameEn: 'Batteries',
      nameFr: 'Batteries',
      parentId: 'cat-electrical',
    ),
    CatalogueCategory(
      id: 'cat-lighting',
      slug: 'lighting',
      nameEn: 'Lighting',
      nameFr: 'Éclairage',
    ),
    CatalogueCategory(
      id: 'cat-headlights',
      slug: 'headlights',
      nameEn: 'Headlights',
      nameFr: 'Phares',
      parentId: 'cat-lighting',
    ),
    CatalogueCategory(
      id: 'cat-body',
      slug: 'body',
      nameEn: 'Body parts',
      nameFr: 'Carrosserie',
    ),
  ];

  static const List<VehicleMakeOption> sampleMakes = [
    VehicleMakeOption(id: 'make-peugeot', name: 'Peugeot'),
    VehicleMakeOption(id: 'make-renault', name: 'Renault'),
    VehicleMakeOption(id: 'make-toyota', name: 'Toyota'),
    VehicleMakeOption(id: 'make-volkswagen', name: 'Volkswagen'),
  ];

  static const List<VehicleModelOption> sampleModels = [
    VehicleModelOption(
      id: 'model-208',
      makeId: 'make-peugeot',
      name: '208',
      yearFrom: 2012,
      yearTo: 2019,
    ),
    VehicleModelOption(
      id: 'model-308',
      makeId: 'make-peugeot',
      name: '308',
      yearFrom: 2013,
      yearTo: 2021,
    ),
    VehicleModelOption(
      id: 'model-clio',
      makeId: 'make-renault',
      name: 'Clio',
      generation: 'IV',
      yearFrom: 2012,
      yearTo: 2020,
    ),
    VehicleModelOption(
      id: 'model-clio-5',
      makeId: 'make-renault',
      name: 'Clio',
      generation: 'V',
      yearFrom: 2018,
    ),
    VehicleModelOption(
      id: 'model-megane',
      makeId: 'make-renault',
      name: 'Mégane',
      yearFrom: 2016,
    ),
    VehicleModelOption(
      id: 'model-corolla',
      makeId: 'make-toyota',
      name: 'Corolla',
      yearFrom: 2019,
    ),
    VehicleModelOption(
      id: 'model-yaris',
      makeId: 'make-toyota',
      name: 'Yaris',
      yearFrom: 2011,
      yearTo: 2020,
    ),
    VehicleModelOption(
      id: 'model-golf',
      makeId: 'make-volkswagen',
      name: 'Golf',
      yearFrom: 2012,
      yearTo: 2020,
    ),
  ];

  @override
  Future<List<CatalogueCategory>> categories() async => sampleCategories;

  @override
  Future<List<VehicleMakeOption>> makes() async => sampleMakes;

  @override
  Future<List<VehicleModelOption>> models(String makeId) async => [
    for (final model in sampleModels)
      if (model.makeId == makeId) model,
  ];
}
