import 'dart:math';

import 'package:dio/dio.dart';

import '../../../../shared/models/part_summary.dart';
import '../../../marketplace/home/data/home_sample_data.dart';

/// What the server read in the search text, shown above the results.
class SearchUnderstanding {
  const SearchUnderstanding({
    this.oemNumber,
    this.vehicle,
    this.year,
    this.condition,
    this.category,
  });

  factory SearchUnderstanding.fromJson(Object? json) {
    if (json is! Map) return const SearchUnderstanding();
    return SearchUnderstanding(
      oemNumber: json['oemNumber'] as String?,
      vehicle: json['vehicle'] as String?,
      year: (json['year'] as num?)?.toInt(),
      condition: switch (json['condition']) {
        'NEW' => PartCondition.brandNew,
        'USED' => PartCondition.used,
        _ => null,
      },
      category: switch (json['category']) {
        {'slug': final String slug} => slug,
        _ => null,
      },
    );
  }

  /// In the server's form: "270600D120".
  final String? oemNumber;

  /// "Toyota Corolla"; results all fit it.
  final String? vehicle;
  final int? year;
  final PartCondition? condition;

  /// Slug of the part type named in the text ("alternateur"): results are
  /// all of that type, unless [SearchFilters.allCategories].
  final String? category;

  bool get isEmpty =>
      oemNumber == null && vehicle == null && year == null && condition == null;
}

/// How results are ordered. The API's names are in [apiName].
enum SearchSort {
  /// Best matches of the text first; with no text, the newest.
  relevance('relevance'),
  newest('newest'),
  priceLowHigh('price_asc'),
  priceHighLow('price_desc');

  const SearchSort(this.apiName);

  final String apiName;
}

/// What the buyer chose in the filter panel. Empty means "any".
class SearchFilters {
  const SearchFilters({
    this.minPriceCents,
    this.maxPriceCents,
    this.conditions = const {},
    this.categorySlug,
    this.brand,
    this.allVehicles = false,
    this.allCategories = false,
  });

  final int? minPriceCents;
  final int? maxPriceCents;
  final Set<PartCondition> conditions;

  /// A part type (category), by slug.
  final String? categorySlug;

  /// A maker ("Valeo").
  final String? brand;

  /// Parts for every vehicle, not only those that fit the buyer's.
  final bool allVehicles;

  /// Every part type, though the text names one ("alternateur" then
  /// searches the word instead).
  final bool allCategories;

  bool get hasPrice => minPriceCents != null || maxPriceCents != null;

  SearchFilters copyWith({
    int? Function()? minPriceCents,
    int? Function()? maxPriceCents,
    Set<PartCondition>? conditions,
    String? Function()? categorySlug,
    String? Function()? brand,
    bool? allVehicles,
    bool? allCategories,
  }) => SearchFilters(
    minPriceCents: minPriceCents != null ? minPriceCents() : this.minPriceCents,
    maxPriceCents: maxPriceCents != null ? maxPriceCents() : this.maxPriceCents,
    conditions: conditions ?? this.conditions,
    categorySlug: categorySlug != null ? categorySlug() : this.categorySlug,
    brand: brand != null ? brand() : this.brand,
    allVehicles: allVehicles ?? this.allVehicles,
    allCategories: allCategories ?? this.allCategories,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.minPriceCents == minPriceCents &&
      other.maxPriceCents == maxPriceCents &&
      other.categorySlug == categorySlug &&
      other.brand == brand &&
      other.allVehicles == allVehicles &&
      other.allCategories == allCategories &&
      other.conditions.length == conditions.length &&
      other.conditions.containsAll(conditions);

  @override
  int get hashCode => Object.hash(
    minPriceCents,
    maxPriceCents,
    categorySlug,
    brand,
    allVehicles,
    allCategories,
    Object.hashAllUnordered(conditions),
  );
}

/// One search: the text, the filters, the order and the page.
class PartSearchRequest {
  const PartSearchRequest(
    this.text, {
    this.page = 1,
    this.pageSize = HttpPartSearchRepository.pageSize,
    this.filters = const SearchFilters(),
    this.sort = SearchSort.relevance,
    this.vehicle,
    this.myVehicle,
  });

  final String text;

  /// From 1.
  final int page;
  final int pageSize;
  final SearchFilters filters;
  final SearchSort sort;

  /// Chosen on the results screen: wins over a vehicle in the text.
  final String? vehicle;

  /// The buyer's vehicle ("Toyota Corolla"), used when the text names none.
  final String? myVehicle;

  Map<String, Object> get queryParameters => {
    if (text.trim().isNotEmpty) 'q': text.trim(),
    'page': page,
    'pageSize': pageSize,
    // The server's default is relevance.
    if (sort != SearchSort.relevance) 'sort': sort.apiName,
    'minPriceCents': ?filters.minPriceCents,
    'maxPriceCents': ?filters.maxPriceCents,
    if (filters.conditions.isNotEmpty)
      'condition': [
        for (final condition in PartCondition.values)
          if (filters.conditions.contains(condition)) condition.apiName,
      ].join(','),
    'category': ?filters.categorySlug,
    'brand': ?filters.brand,
    if (filters.allVehicles) 'allVehicles': 'true',
    if (filters.allCategories) 'allCategories': 'true',
    'vehicle': ?vehicle,
    'myVehicle': ?myVehicle,
  };
}

/// A part type in the filter panel, with how many results it has.
class CategoryFacet {
  const CategoryFacet({
    required this.slug,
    required this.nameEn,
    required this.nameFr,
    required this.count,
  });

  final String slug;
  final String nameEn;
  final String nameFr;
  final int count;

  String name(String languageCode) => languageCode == 'en' ? nameEn : nameFr;
}

/// A maker in the filter panel, with how many results it has.
class BrandFacet {
  const BrandFacet({required this.name, required this.count});

  final String name;
  final int count;
}

/// Counts for the filter panel. Each is counted with the other filters
/// applied but not itself, so it says what choosing it would give.
class SearchFacets {
  const SearchFacets({
    this.conditions = const {},
    this.categories = const [],
    this.brands = const [],
    this.minPriceCents,
    this.maxPriceCents,
    this.fitting,
    this.allVehicles,
  });

  factory SearchFacets.fromJson(Object? json) {
    if (json is! Map) return const SearchFacets();
    final conditions = json['conditions'];
    final price = json['price'];
    final vehicle = json['vehicle'];
    return SearchFacets(
      conditions: {
        if (conditions is Map)
          for (final condition in PartCondition.values)
            condition: (conditions[condition.apiName] as num?)?.toInt() ?? 0,
      },
      categories: [
        for (final item in json['categories'] as List? ?? const [])
          if (item is Map && item['slug'] is String)
            CategoryFacet(
              slug: item['slug'] as String,
              nameEn: item['nameEn'] as String? ?? item['slug'] as String,
              nameFr: item['nameFr'] as String? ?? item['slug'] as String,
              count: (item['count'] as num?)?.toInt() ?? 0,
            ),
      ],
      brands: [
        for (final item in json['brands'] as List? ?? const [])
          if (item is Map && item['name'] is String)
            BrandFacet(
              name: item['name'] as String,
              count: (item['count'] as num?)?.toInt() ?? 0,
            ),
      ],
      minPriceCents: price is Map ? (price['minCents'] as num?)?.toInt() : null,
      maxPriceCents: price is Map ? (price['maxCents'] as num?)?.toInt() : null,
      fitting: vehicle is Map ? (vehicle['fitting'] as num?)?.toInt() : null,
      allVehicles: vehicle is Map ? (vehicle['all'] as num?)?.toInt() : null,
    );
  }

  final Map<PartCondition, int> conditions;
  final List<CategoryFacet> categories;
  final List<BrandFacet> brands;

  /// Cheapest and dearest result, the price filter left out.
  final int? minPriceCents;
  final int? maxPriceCents;

  /// Results that fit the vehicle, and results for every vehicle.
  final int? fitting;
  final int? allVehicles;
}

/// One page of results.
class PartSearchPage {
  const PartSearchPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    this.understood = const SearchUnderstanding(),
    this.relaxed = false,
    this.vehicle,
    this.vehicleApplied = false,
    this.fittingIds = const {},
    this.facets = const SearchFacets(),
  });

  factory PartSearchPage.fromJson(Map<String, dynamic> json) {
    final items = [
      for (final item in json['items'] as List? ?? const [])
        if (item is Map<String, dynamic>) item,
    ];
    final vehicle = json['vehicle'];
    return PartSearchPage(
      items: [for (final item in items) PartSummary.fromApi(item)],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
      understood: SearchUnderstanding.fromJson(json['understood']),
      relaxed: json['relaxed'] == true,
      vehicle: vehicle is Map ? vehicle['name'] as String? : null,
      vehicleApplied: vehicle is Map && vehicle['applied'] == true,
      fittingIds: {
        for (final item in items)
          if (item['fits'] == true && item['id'] is String)
            item['id'] as String,
      },
      facets: SearchFacets.fromJson(json['facets']),
    );
  }

  final List<PartSummary> items;

  /// All the matches, not only this page's.
  final int total;
  final int page;
  final int pageSize;
  final SearchUnderstanding understood;

  /// No part had every word: these have some of them.
  final bool relaxed;

  /// The vehicle the search knows (from the text, the filters or the
  /// buyer's own), e.g. "Toyota Corolla".
  final String? vehicle;

  /// Only parts that fit [vehicle] are shown.
  final bool vehicleApplied;

  /// This page's parts that fit [vehicle].
  final Set<String> fittingIds;
  final SearchFacets facets;

  bool get hasMore => page * pageSize < total;

  int get pageCount => total == 0 ? 0 : (total + pageSize - 1) ~/ pageSize;
}

enum SuggestionType { oem, vehicle, category, part }

/// A completion of what is being typed, shown under the search box.
class SearchSuggestion {
  const SearchSuggestion({required this.type, required this.text, this.detail});

  static SearchSuggestion? fromJson(Object? json) {
    if (json is! Map || json['text'] is! String) return null;
    return SearchSuggestion(
      type:
          SuggestionType.values.asNameMap()[json['type']] ??
          SuggestionType.part,
      text: json['text'] as String,
      detail: json['detail'] as String?,
    );
  }

  final SuggestionType type;

  /// What goes in the search box.
  final String text;

  /// The part's title, for an OEM number.
  final String? detail;
}

/// Parts on sale, from the one search box.
abstract interface class PartSearchRepository {
  /// Throws on network or server errors.
  Future<PartSearchPage> search(PartSearchRequest request);

  /// Completions of [text] (from its first letter): part numbers, vehicles,
  /// categories and part titles. [language] names the categories.
  Future<List<SearchSuggestion>> suggest(String text, {String language});
}

/// `GET /search/listings` on the Thriio API (public, no sign-in).
class HttpPartSearchRepository implements PartSearchRepository {
  HttpPartSearchRepository(this._dio);

  static const int pageSize = 10;

  final Dio _dio;

  @override
  Future<PartSearchPage> search(PartSearchRequest request) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/search/listings',
      queryParameters: request.queryParameters,
    );
    return PartSearchPage.fromJson(response.data ?? const {});
  }

  @override
  Future<List<SearchSuggestion>> suggest(
    String text, {
    String language = 'fr',
  }) async {
    if (text.trim().isEmpty) return const [];
    final response = await _dio.get<Map<String, dynamic>>(
      '/search/suggestions',
      queryParameters: {'q': text.trim(), 'lang': language},
    );
    return [
      for (final item in response.data?['suggestions'] as List? ?? const [])
        ?SearchSuggestion.fromJson(item),
    ];
  }
}

/// Offline stand-in and for tests: every word must be in a sample part's
/// name or vehicle.
class FakePartSearchRepository implements PartSearchRepository {
  FakePartSearchRepository({
    List<PartSummary>? parts,
    this.delay = Duration.zero,
  }) : parts = parts ?? HomeSampleData.featuredParts;

  final List<PartSummary> parts;
  final Duration delay;

  /// The texts searched, for tests.
  final List<String> searched = [];

  @override
  Future<PartSearchPage> search(PartSearchRequest request) async {
    searched.add(request.text);
    await Future<void>.delayed(delay);
    final words = request.text.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((word) => word.length < 3);
    final filters = request.filters;
    bool matchesText(PartSummary part) =>
        words.isEmpty ||
        words.every(
          (word) => '${part.name} ${part.vehicle} ${part.oemNumber ?? ''}'
              .toLowerCase()
              .contains(word),
        );
    bool matchesPrice(PartSummary part) =>
        (filters.minPriceCents == null ||
            part.priceInCents >= filters.minPriceCents!) &&
        (filters.maxPriceCents == null ||
            part.priceInCents <= filters.maxPriceCents!);
    bool matchesCondition(PartSummary part) =>
        filters.conditions.isEmpty ||
        filters.conditions.contains(part.condition);

    final priced = [
      for (final part in parts)
        if (matchesText(part) && matchesCondition(part)) part,
    ];
    final found = [
      for (final part in priced)
        if (matchesPrice(part)) part,
    ];
    switch (request.sort) {
      case SearchSort.relevance:
        // Names starting with the first word come first.
        if (words.isNotEmpty) {
          bool first(PartSummary part) =>
              part.name.toLowerCase().startsWith(words.first);
          final ranked = [
            ...found.where(first),
            ...found.where((part) => !first(part)),
          ];
          found
            ..clear()
            ..addAll(ranked);
        }
      case SearchSort.newest:
        break;
      case SearchSort.priceLowHigh:
        found.sort((a, b) => a.priceInCents.compareTo(b.priceInCents));
      case SearchSort.priceHighLow:
        found.sort((a, b) => b.priceInCents.compareTo(a.priceInCents));
    }
    final prices = [for (final part in priced) part.priceInCents];
    final size = request.pageSize;
    return PartSearchPage(
      items: found.skip((request.page - 1) * size).take(size).toList(),
      total: found.length,
      page: request.page,
      pageSize: size,
      facets: SearchFacets(
        conditions: {
          for (final condition in PartCondition.values)
            condition: parts
                .where(
                  (p) =>
                      matchesText(p) &&
                      matchesPrice(p) &&
                      p.condition == condition,
                )
                .length,
        },
        minPriceCents: prices.isEmpty ? null : prices.reduce(min),
        maxPriceCents: prices.isEmpty ? null : prices.reduce(max),
      ),
    );
  }

  @override
  Future<List<SearchSuggestion>> suggest(
    String text, {
    String language = 'fr',
  }) async {
    final typed = text.trim().toLowerCase();
    if (typed.isEmpty) return const [];
    final digits = RegExp(r'\d').hasMatch(typed);
    final key = typed.replaceAll(RegExp(r'[^a-z0-9]'), '');
    return [
      if (digits)
        for (final part in parts)
          if (part.oemNumber case final oem?
              when oem
                  .toLowerCase()
                  .replaceAll(RegExp(r'[^a-z0-9]'), '')
                  .startsWith(key))
            SearchSuggestion(
              type: SuggestionType.oem,
              text: oem,
              detail: part.name,
            ),
      for (final part in parts)
        if (part.name
                .toLowerCase()
                .split(RegExp(r'\s+'))
                .any((word) => word.startsWith(typed)) ||
            part.name.toLowerCase().startsWith(typed))
          SearchSuggestion(type: SuggestionType.part, text: part.name),
    ].take(8).toList();
  }
}
