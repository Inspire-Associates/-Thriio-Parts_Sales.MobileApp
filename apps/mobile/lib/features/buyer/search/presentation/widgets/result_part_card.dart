import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/models/part_summary.dart';
import '../../../../../shared/utilities/price_formatter.dart';
import '../../../../../shared/widgets/cards/part_picture.dart';
import '../../../../../shared/widgets/rating/seller_stars.dart';

/// "2–4 days", "1 day", or null when the seller gave no delivery time.
String? deliveryLabel(AppLocalizations l10n, PartSummary part) {
  final min = part.deliveryDaysMin;
  final max = part.deliveryDaysMax ?? min;
  if (max == null) return null;
  if (min == null || min == max) return l10n.resultsDeliveryDays(max);
  return l10n.resultsDeliveryRange(min, max);
}

/// White card with a soft shadow, as on the results design.
BoxDecoration resultsCardDecoration({
  Color color = AppColors.surface,
  double radius = 20,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: const Color(0xFFE6E8F2)),
  boxShadow: [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.07),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ],
);

/// A result: picture with the save heart, title, vehicle, whether it fits
/// the buyer's vehicle, condition, OEM number and seller, then the price
/// and Add to cart. Three columns on a wide screen; on a phone the price
/// row goes under, so long French titles keep their room.
class ResultPartCard extends StatelessWidget {
  const ResultPartCard({
    super.key,
    required this.part,
    required this.saved,
    required this.onOpen,
    required this.onToggleSaved,
    this.fits,
    this.onAddToCart,
  });

  static const double wideFrom = 560;

  final PartSummary part;
  final bool saved;

  /// Fits the buyer's vehicle; null when no vehicle is known.
  final bool? fits;
  final VoidCallback onOpen;
  final VoidCallback onToggleSaved;

  /// Null hides the button (seller accounts can't buy).
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: resultsCardDecoration(),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= wideFrom;
                final picture = _Picture(
                  part: part,
                  size: wide ? 140 : 104,
                  saved: saved,
                  onToggleSaved: onToggleSaved,
                  tooltip: saved
                      ? l10n.partRemoveFromFavourites
                      : l10n.partAddToFavourites,
                );
                final info = _Info(part: part, fits: fits);
                final price = Text(
                  PriceFormatter.format(
                    priceInCents: part.priceInCents,
                    languageCode: language,
                  ),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                );
                // Search only lists parts on sale: each is in stock.
                final stock = Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ResultPill(
                      label: l10n.resultsInStock,
                      background: AppColors.mint,
                      color: AppColors.success,
                    ),
                    if (deliveryLabel(l10n, part) case final days?)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            size: 17,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              days,
                              style: AppTypography.supporting.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                );
                final add = onAddToCart == null
                    ? null
                    : FilledButton.icon(
                        onPressed: onAddToCart,
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 19,
                        ),
                        label: Text(
                          l10n.partAddToCart,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.darkTeal,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          textStyle: AppTypography.button.copyWith(
                            fontSize: 14.5,
                          ),
                        ),
                      );

                if (wide) {
                  return Row(
                    children: [
                      picture,
                      const SizedBox(width: 14),
                      Expanded(child: info),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 180,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            price,
                            const SizedBox(height: 6),
                            stock,
                            if (add != null) ...[
                              const SizedBox(height: 10),
                              add,
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        picture,
                        const SizedBox(width: 12),
                        Expanded(child: info),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: price,
                              ),
                              const SizedBox(height: 4),
                              stock,
                            ],
                          ),
                        ),
                        if (add != null) ...[
                          const SizedBox(width: 10),
                          Flexible(flex: 2, child: add),
                        ],
                      ],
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

class _Picture extends StatelessWidget {
  const _Picture({
    required this.part,
    required this.size,
    required this.saved,
    required this.onToggleSaved,
    required this.tooltip,
  });

  final PartSummary part;
  final double size;
  final bool saved;
  final VoidCallback onToggleSaved;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: PartPicture(
                part: part,
                fit: BoxFit.contain,
                iconSize: size * 0.4,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: tooltip,
              onPressed: onToggleSaved,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface.withValues(alpha: 0.9),
              ),
              icon: Icon(
                saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 20,
                color: saved ? AppColors.error : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.part, required this.fits});

  final PartSummary part;
  final bool? fits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final supporting = AppTypography.supporting.copyWith(fontSize: 12.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          part.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.cardHeading.copyWith(
            fontSize: 16,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        if ([?part.brand, if (part.vehicle.isNotEmpty) part.vehicle]
            case final line when line.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            line.join(' • '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: supporting,
          ),
        ],
        const SizedBox(height: 7),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (fits case final fits?)
              ResultPill(
                label: fits ? l10n.resultsFits : l10n.resultsCheckFit,
                icon: fits
                    ? Icons.check_circle_rounded
                    : Icons.help_outline_rounded,
                background: fits ? AppColors.mint : const Color(0xFFFFF4E5),
                color: fits ? AppColors.darkTeal : AppColors.warning,
              ),
            ResultPill(
              label: switch (part.condition) {
                PartCondition.brandNew => l10n.partConditionNew,
                PartCondition.used => l10n.partConditionUsed,
                PartCondition.refurbished => l10n.partConditionRefurbished,
              },
              background: AppColors.lavender,
              color: AppColors.darkPurple,
            ),
          ],
        ),
        if (part.oemNumber case final oem? when oem.isNotEmpty) ...[
          const SizedBox(height: 7),
          _IconLine(
            icon: Icons.qr_code_2_rounded,
            text: l10n.resultsOem(oem),
            style: supporting.copyWith(color: AppColors.textPrimary),
          ),
        ],
        if (part.sellerName case final seller? when seller.isNotEmpty) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  seller,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: supporting.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Search only shows verified sellers' parts.
              Tooltip(
                message: l10n.resultsVerifiedSeller,
                child: const Icon(
                  Icons.verified_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
        if (part.sellerRating case final rating?) ...[
          const SizedBox(height: 4),
          SellerStars(rating: rating, count: part.sellerReviewCount),
        ],
      ],
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// Rounded tag: "Fits your vehicle", "New", "Vehicle Matched".
class ResultPill extends StatelessWidget {
  const ResultPill({
    super.key,
    required this.label,
    required this.background,
    required this.color,
    this.icon,
  });

  final String label;
  final Color background;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
