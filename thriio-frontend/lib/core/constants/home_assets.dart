class HomeAssets {
  HomeAssets._();

  static const String _base = 'assets/images/home';

  // Promotional banners
  static const String marketplaceBanner =
      '$_base/banners/marketplace_banner.png';

  // Category pictures: assets/images/categories/(category id).png
  static const String _categories = 'assets/images/categories';

  static String category(String id) => '$_categories/$id.png';

  /// Alternator, oil filter, turbo and headlight on the wave.
  static const String categoriesHero = '$_categories/categories_hero.png';

  static const String engineParts = '$_categories/engine_parts.png';

  static const String electrical = '$_categories/electrical.png';

  static const String lighting = '$_categories/lighting.png';

  // Featured products
  static const String engineOilFilter = '$_base/products/engine_oil_filter.png';

  static const String airFilter = '$_base/products/air_filter.png';
}
