import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Star colour of ratings.
const Color starColor = Color(0xFFF5A623);

/// "★★★★½ 4.7 (3)": a seller's average from buyers' reviews. Read out as
/// "Rated 4.7 out of 5, 3 reviews".
class SellerStars extends StatelessWidget {
  const SellerStars({
    super.key,
    required this.rating,
    required this.count,
    this.size = 15,
  });

  final double rating;
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final average = language == 'fr'
        ? rating.toStringAsFixed(1).replaceAll('.', ',')
        : rating.toStringAsFixed(1);

    return Semantics(
      label: l10n.sellerRatingLabel(average, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++)
            Icon(
              rating >= star - 0.25
                  ? Icons.star_rounded
                  : rating >= star - 0.75
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              size: size,
              color: starColor,
            ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$average ($count)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: size * 0.82,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Five stars to tap, for rating a seller.
class StarPicker extends StatelessWidget {
  const StarPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40,
  });

  /// 0 when none is chosen yet.
  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= 5; star++)
          Semantics(
            button: true,
            selected: star == value,
            label: l10n.reviewStars(star),
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => onChanged(star),
              radius: size * 0.6,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  star <= value
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: size,
                  color: starColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
