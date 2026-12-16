import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/part_summary.dart';
import '../../utilities/price_formatter.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.part,
    required this.onTap,
    required this.onAddToCart,
    required this.onFavouriteToggle,
    this.isFavourite = false,
    this.horizontal = false,
  });

  final PartSummary part;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final VoidCallback onFavouriteToggle;
  final bool isFavourite;

  /// Image beside the details (wide cards). Set by the parent, since
  /// LayoutBuilder cannot sit inside IntrinsicHeight.
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final price = PriceFormatter.format(
      priceInCents: part.priceInCents,

      languageCode: Localizations.localeOf(context).languageCode,
    );

    final isNew = part.condition == PartCondition.brandNew;

    return Material(
      color: AppColors.surface,

      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(18),

        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),

            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.2),
            ),

            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.045),

                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),

            child: Builder(
              builder: (context) {
                final image = _ProductImage(
                  part: part,
                  height: horizontal ? 135 : 100,
                );

                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Text(
                      part.name,

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 1),

                    Text(
                      '(${part.vehicle})',

                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),

                    if (part.isVerifiedSeller) ...[
                      const SizedBox(height: 3),

                      Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.accent,
                            size: 14,
                          ),

                          const SizedBox(width: 4),

                          Expanded(
                            child: Text(
                              l10n.partVerifiedSeller,

                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 3),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),

                      decoration: BoxDecoration(
                        color: isNew ? AppColors.lavender : AppColors.mint,

                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Text(
                        isNew ? l10n.partConditionNew : l10n.partConditionUsed,

                        style: TextStyle(
                          color: isNew
                              ? AppColors.darkPurple
                              : AppColors.darkTeal,

                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,

                            child: Text(
                              price,

                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 4),

                        _CartButton(
                          onPressed: onAddToCart,
                          tooltip: l10n.partAddToCart,
                        ),
                      ],
                    ),
                  ],
                );

                return Stack(
                  children: [
                    if (horizontal)
                      Padding(
                        padding: const EdgeInsets.only(right: 22),

                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,

                          children: [
                            Expanded(flex: 36, child: image),

                            const SizedBox(width: 10),

                            Expanded(flex: 64, child: details),
                          ],
                        ),
                      )
                    else
                      Column(
                        mainAxisSize: MainAxisSize.min,

                        crossAxisAlignment: CrossAxisAlignment.stretch,

                        children: [image, const SizedBox(height: 6), details],
                      ),

                    Positioned(
                      top: 0,
                      right: 0,

                      child: IconButton(
                        onPressed: onFavouriteToggle,

                        tooltip: isFavourite
                            ? l10n.partRemoveFromFavourites
                            : l10n.partAddToFavourites,

                        icon: Icon(
                          isFavourite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,

                          size: 21,

                          color: isFavourite
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.part, required this.height});

  final PartSummary part;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(part.icon, size: 42, color: AppColors.secondary);

    return SizedBox(
      height: height,
      width: double.infinity,

      child: part.imageAsset != null
          ? Image.asset(
              part.imageAsset!,
              fit: BoxFit.contain,
              semanticLabel: part.name,

              errorBuilder: (context, error, stackTrace) {
                return fallback;
              },
            )
          : fallback,
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.onPressed, required this.tooltip});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,

      child: Material(
        color: AppColors.darkTeal,

        borderRadius: BorderRadius.circular(12),

        child: InkWell(
          onTap: onPressed,

          borderRadius: BorderRadius.circular(12),

          child: const SizedBox(
            width: 44,
            height: 44,

            child: Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.white,
              size: 23,
            ),
          ),
        ),
      ),
    );
  }
}
