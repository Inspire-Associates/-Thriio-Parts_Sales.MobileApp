import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// Section title with an icon and an optional "View All" link.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.iconColor = AppColors.secondary,
    this.onViewAll,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Icon(icon, color: iconColor, size: 26),

        const SizedBox(width: AppSpacing.sm + 2),

        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Manrope',
                color: AppColors.primary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),

        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,

            style: TextButton.styleFrom(
              foregroundColor: AppColors.darkPurple,
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.homeViewAll,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
      ],
    );
  }
}
