import 'dart:math' as math;

/// A part category from the API's catalogue; sub-categories have a parent.
class CatalogueCategory {
  const CatalogueCategory({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameFr,
    this.parentId,
  });

  factory CatalogueCategory.fromJson(Map<String, dynamic> json) =>
      CatalogueCategory(
        id: json['id'] as String,
        slug: json['slug'] as String? ?? '',
        nameEn: json['nameEn'] as String? ?? '',
        nameFr: json['nameFr'] as String? ?? '',
        parentId: json['parentId'] as String?,
      );

  final String id;
  final String slug;
  final String nameEn;
  final String nameFr;
  final String? parentId;

  String name(String languageCode) =>
      languageCode == 'fr' && nameFr.isNotEmpty ? nameFr : nameEn;
}

/// The categories as the picker shows them: each top category with its
/// sub-categories. A top category without any can be chosen itself.
class CategoryGroup {
  const CategoryGroup(this.parent, this.children);

  final CatalogueCategory parent;
  final List<CatalogueCategory> children;

  /// What a seller can pick in this group.
  List<CatalogueCategory> get choices => children.isEmpty ? [parent] : children;

  static List<CategoryGroup> of(List<CatalogueCategory> categories) {
    final ids = {for (final category in categories) category.id};
    return [
      for (final parent in categories)
        // A sub-category whose parent is switched off counts as a top one.
        if (parent.parentId == null || !ids.contains(parent.parentId))
          CategoryGroup(parent, [
            for (final child in categories)
              if (child.parentId == parent.id) child,
          ]),
    ];
  }
}

class VehicleMakeOption {
  const VehicleMakeOption({required this.id, required this.name});

  factory VehicleMakeOption.fromJson(Map<String, dynamic> json) =>
      VehicleMakeOption(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}

class VehicleModelOption {
  const VehicleModelOption({
    required this.id,
    required this.makeId,
    required this.name,
    this.generation,
    this.yearFrom,
    this.yearTo,
  });

  factory VehicleModelOption.fromJson(Map<String, dynamic> json) =>
      VehicleModelOption(
        id: json['id'] as String,
        makeId: json['makeId'] as String? ?? '',
        name: json['name'] as String,
        generation: json['generation'] as String?,
        yearFrom: (json['yearFrom'] as num?)?.toInt(),
        yearTo: (json['yearTo'] as num?)?.toInt(),
      );

  final String id;
  final String makeId;
  final String name;

  /// "IV", "E90"; null when the name had only one generation.
  final String? generation;
  final int? yearFrom;
  final int? yearTo;
}

/// The model called [name] sharing the most years with [yearFrom] to
/// [yearTo]; null when none does. A model can have several generations.
VehicleModelOption? closestModel(
  List<VehicleModelOption> models, {
  required String name,
  required int yearFrom,
  required int yearTo,
}) {
  VehicleModelOption? best;
  var most = 0;
  for (final model in models) {
    if (model.name.toLowerCase() != name.toLowerCase()) continue;
    final from = math.max(model.yearFrom ?? yearFrom, yearFrom);
    final to = math.min(model.yearTo ?? yearTo, yearTo);
    final shared = to - from + 1;
    if (shared <= most) continue;
    most = shared;
    best = model;
  }
  return best;
}
