import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// Search field on the Home screen.
///
/// It works like a button: tapping it opens the Search tab, where the
/// real text field, OEM search and natural-language search live.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.onTap,
    required this.onCameraTap,
  });

  final VoidCallback onTap;
  final VoidCallback onCameraTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              textField: false,
              label: l10n.homeSearchHint,
              excludeSemantics: true,

              child: InkWell(
                onTap: onTap,

                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.xl),
                ),

                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md - 2,
                  ),

                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),

                      const SizedBox(width: AppSpacing.sm + 4),

                      Expanded(
                        child: Text(
                          l10n.homeSearchHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          IconButton(
            onPressed: onCameraTap,
            tooltip: l10n.homeSearchByPhoto,
            icon: const Icon(
              Icons.photo_camera_outlined,
              color: AppColors.secondary,
              size: 26,
            ),
          ),

          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}
