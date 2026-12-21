import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/constants/home_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/text/fitting_font_size.dart';
import '../../../../buyer/cart/application/cart_controller.dart';
import '../../../../buyer/cart/presentation/part_actions.dart';
import '../../../home/presentation/widgets/home_header.dart';
import '../../data/part_categories.dart';

/// Every part category, opened from Home ("View all" or a category),
/// with a search to narrow them.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  static const double _maxContentWidth = 900;

  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Case and accents ignored: "electrique" finds "Électrique".
  static String _fold(String text) {
    const from = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæ';
    const to = 'aaaaaaceeeeiiiinooooouuuuyyoa';
    final lower = text.toLowerCase();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      final index = from.indexOf(char);
      buffer.write(index < 0 ? char : to[index]);
    }
    return buffer.toString().trim();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.buyerHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _fold(_query);
    final categories = [
      for (final category in PartCategories.all)
        if (query.isEmpty ||
            _fold('${category.label(l10n)} ${category.keywords}')
                .contains(query))
          category,
    ];

    final showCart = ref.watch(cartAvailableProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              children: [
                // Back, logo, notifications and cart.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      HeaderIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: _back,
                      ),
                      const Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AppLogo(width: 120),
                          ),
                        ),
                      ),
                      HeaderIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: l10n.notifications,
                        onPressed: () => context.push(AppRoutes.notifications),
                      ),
                      if (showCart) ...[
                        const SizedBox(width: 8),
                        HeaderIconButton(
                          icon: Icons.shopping_cart_outlined,
                          tooltip: cartCount == 0
                              ? l10n.cart
                              : l10n.cartWithCount(cartCount),
                          onPressed: () => context.push(AppRoutes.cart),
                          badge: cartCount > 0
                              ? HeaderCountBadge(cartCount)
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                    children: [
                      const _CategoriesHeader(),
                      const SizedBox(height: 10),
                      _SearchField(
                        controller: _search,
                        onChanged: (value) => setState(() => _query = value),
                      ),
                      const SizedBox(height: 18),
                      if (categories.isEmpty)
                        _NoMatch(
                          query: _query.trim(),
                          onSearchAll: () => context.go(AppRoutes.buyerSearch),
                        )
                      else
                        _CategoryGrid(
                          categories: categories,
                          onTap: (category) => context.push(
                            AppRoutes.categoryPartsFor(category.id),
                          ),
                          onAll: () => context.go(AppRoutes.buyerSearch),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =========================
// Header: icon, title, subtitle and the parts illustration
// =========================

class _CategoriesHeader extends StatelessWidget {
  const _CategoriesHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final narrow = width < 420;
        // The picture never squeezes the title: dropped on tiny screens
        // or with very large text.
        final showArt = width >= 300 && scale <= 1.5;
        final artWidth = (width * (narrow ? 0.46 : 0.44)).clamp(150.0, 460.0);

        final text = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // The same grid icon as "Shop by Category" on Home.
            ExcludeSemantics(
              child: Icon(
                Icons.grid_view_rounded,
                size: narrow ? 40 : 40,
                color: AppColors.accent,
              ),
            ),
            SizedBox(width: narrow ? 8 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.categoriesTitle,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontSize: narrow ? 26 : 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.categoriesSubtitle,
                    style: TextStyle(
                      fontSize: narrow ? 13.5 : 15.5,
                      height: 1.3,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: text),
            if (showArt) ...[
              const SizedBox(width: 8),
              ExcludeSemantics(
                child: SizedBox(
                  width: artWidth,
                  height: artWidth / _heroAspect,
                  child: const _HeroPicture(),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Width / height of categories_hero.png.
const double _heroAspect = 473 / 184;

/// Alternator, oil filter, turbo and headlight on the wave. Its left edge
/// fades out, so it melts into the page instead of ending in a straight
/// line.
class _HeroPicture extends StatelessWidget {
  const _HeroPicture();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0x00000000), Color(0xFF000000)],
        stops: [0, 0.22],
      ).createShader(bounds),
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
        child: Image.asset(
          HomeAssets.categoriesHero,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

// =========================
// Search
// =========================

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      borderSide: const BorderSide(color: AppColors.border, width: 1.2),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: AppColors.primary, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            hintText: l10n.categoriesSearchHint,
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 14, right: 8),
              child: Icon(
                Icons.search_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(
                color: AppColors.secondary,
                width: 1.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query, required this.onSearchAll});

  final String query;
  final VoidCallback onSearchAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 48,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.categoriesNoMatch(query),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onSearchAll,
            icon: const Icon(Icons.search_rounded),
            label: Text(l10n.categoriesSearchAll),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(48, 48),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================
// Grid
// =========================

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.onTap,
    required this.onAll,
  });

  final List<PartCategory> categories;
  final ValueChanged<PartCategory> onTap;
  final VoidCallback onAll;

  /// Parts in [category]. Sample figures in debug builds only: a released
  /// app shows no number until the catalogue API gives real ones.
  static int? countFor(PartCategory category) =>
      kDebugMode ? category.sampleCount : null;

  static const double _gap = 10;

  /// The size at which every title keeps whole words, or null below 12.
  static double? _uniformTitleSize(
    BuildContext context,
    List<String> titles,
    double titleWidth, {
    required double base,
  }) {
    var size = base;
    for (final title in titles) {
      final fit = tryFittingFontSize(
        context,
        title,
        _CategoryTile.titleStyle,
        titleWidth,
        base: size,
        min: 12,
      );
      if (fit == null) return null;
      size = fit;
    }
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final titles = [
          for (final category in categories) category.label(l10n),
          l10n.categoryAll,
        ];

        // Four across like the design, three on phones, two with large
        // text: the most columns where every name keeps whole words at a
        // readable size. One size for all tiles, so the grid looks even.
        var columns = scale > 1.3
            ? 2
            : width >= 560
            ? 4
            : width >= 300
            ? 3
            : 2;
        double tileWidth;
        double? titleSize;
        while (true) {
          tileWidth = (width - (columns - 1) * _gap) / columns;
          // Minus the card border too.
          final titleWidth = tileWidth - _CategoryTile.horizontalPadding - 2;
          titleSize = _uniformTitleSize(
            context,
            titles,
            titleWidth,
            // Larger on tablets.
            base: tileWidth >= 180 ? 17 : (columns >= 3 ? 14.5 : 15.5),
          );
          if (titleSize != null || columns == 2) break;
          columns--;
        }
        titleSize ??= 12;
        final imageHeight = (tileWidth * 0.58).clamp(56.0, 120.0);

        final tiles = <Widget>[
          for (final category in categories)
            _CategoryTile(
              title: category.label(l10n),
              subtitle: switch (countFor(category)) {
                final count? => l10n.categoryItemCount(numbers.format(count)),
                null => null,
              },
              imageHeight: imageHeight,
              titleSize: titleSize,
              picture: _CategoryPicture(category: category),
              onTap: () => onTap(category),
            ),
          _CategoryTile(
            title: l10n.categoryAll,
            subtitle: l10n.categoryAllSubtitle,
            imageHeight: imageHeight,
            titleSize: titleSize,
            highlighted: true,
            picture: Icon(
              Icons.grid_view_outlined,
              size: (imageHeight * 0.62).clamp(36.0, 64.0),
              color: AppColors.darkPurple,
            ),
            onTap: onAll,
          ),
        ];

        return Column(
          children: [
            for (int start = 0; start < tiles.length; start += columns) ...[
              if (start > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < columns; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      Expanded(
                        child: start + i < tiles.length
                            ? tiles[start + i]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CategoryPicture extends StatelessWidget {
  const _CategoryPicture({required this.category});

  final PartCategory category;

  @override
  Widget build(BuildContext context) {
    final icon = LayoutBuilder(
      builder: (context, constraints) => Container(
        width: constraints.maxHeight * 0.92,
        height: constraints.maxHeight * 0.92,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.lavender, AppColors.mint],
          ),
        ),
        child: Icon(
          category.icon,
          size: constraints.maxHeight * 0.5,
          color: AppColors.darkPurple,
        ),
      ),
    );

    return Image.asset(
      category.image,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => Center(child: icon),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.subtitle,
    required this.imageHeight,
    required this.titleSize,
    required this.picture,
    required this.onTap,
    this.highlighted = false,
  });

  /// Left and right padding of the card, and the gap kept after the title.
  static const double horizontalPadding = 10 + 4 + 6;

  static const titleStyle = TextStyle(
    fontFamily: AppTypography.headingFont,
    color: AppColors.primary,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );

  /// The same for every tile of the grid.
  final double titleSize;

  final String title;

  /// "1,240+ items"; null hides it.
  final String? subtitle;
  final double imageHeight;
  final Widget picture;
  final VoidCallback onTap;

  /// "All Categories": lavender card.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: Material(
        color: highlighted ? AppColors.lavender : AppColors.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(10, 12, 4, 12),
            decoration: BoxDecoration(
              color: highlighted ? AppColors.lavender : AppColors.surface,
              borderRadius: radius,
              border: Border.all(
                color: AppColors.secondary.withValues(
                  alpha: highlighted ? 0.28 : 0.14,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: imageHeight, child: picture),
                const SizedBox(height: 10),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    title,
                    style: titleStyle.copyWith(fontSize: titleSize),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      // "1,240+ items" on one line, slightly smaller if needed.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          subtitle ?? '',
                          maxLines: 1,
                          style: TextStyle(
                            color: highlighted
                                ? AppColors.textSecondary
                                : AppColors.darkTeal,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.darkPurple,
                      size: 22,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
