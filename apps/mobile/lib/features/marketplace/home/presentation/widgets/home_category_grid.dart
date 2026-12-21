import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../data/home_sample_data.dart';

class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<HomeCategory> categories;
  final ValueChanged<HomeCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        final int columns;

        if (constraints.maxWidth < 300 || textScale > 1.4) {
          columns = 2;
        } else {
          columns = 4;
        }

        final tileWidth =
            (constraints.maxWidth - ((columns - 1) * 4)) / columns;

        final imageHeight = (tileWidth * 0.62).clamp(40.0, 100.0).toDouble();

        return Column(
          children: [
            for (
              int start = 0;
              start < categories.length;
              start += columns
            ) ...[
              if (start > 0) const SizedBox(height: 4),

              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    for (int i = 0; i < columns; i++) ...[
                      if (i > 0) const SizedBox(width: 4),

                      Expanded(
                        child: start + i < categories.length
                            ? _CategoryTile(
                                category: categories[start + i],

                                label: categories[start + i].label(l10n),

                                imageHeight: imageHeight,

                                onTap: () {
                                  onCategoryTap(categories[start + i]);
                                },
                              )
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

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.label,
    required this.imageHeight,
    required this.onTap,
  });

  final HomeCategory category;
  final String label;
  final double imageHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fallbackIcon = Icon(
      category.icon,

      size: imageHeight * 0.8,

      color: AppColors.darkPurple,
    );

    return Material(
      color: category.isMore ? AppColors.lavender : AppColors.white,

      borderRadius: BorderRadius.circular(15),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(15),

        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),

            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.16),
            ),

            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.035),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                SizedBox(
                  width: double.infinity,
                  height: imageHeight,

                  child: category.imageAsset != null
                      ? Image.asset(
                          category.imageAsset!,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,

                          errorBuilder: (context, error, stackTrace) {
                            return fallbackIcon;
                          },
                        )
                      : fallbackIcon,
                ),

                const SizedBox(height: 5),

                Text(
                  label,

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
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
