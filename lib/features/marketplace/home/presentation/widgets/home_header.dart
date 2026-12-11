import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';

/// Top bar: Thriio logo on the left; language, notifications and the
/// profile icon on the right (in that order).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.hasUnreadNotifications,
    required this.onNotificationsPressed,
    required this.onProfilePressed,
  });

  final bool hasUnreadNotifications;
  final VoidCallback onNotificationsPressed;

  /// Called with the profile icon's on-screen rect, so the popup can open
  /// right under it.
  final ValueChanged<Rect> onProfilePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),

      child: Row(
        children: [
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AppLogo(width: 118),
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          const LanguageSelector(compact: true),

          const SizedBox(width: AppSpacing.sm),

          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: l10n.notifications,
            onPressed: onNotificationsPressed,
            showDot: hasUnreadNotifications,
          ),

          const SizedBox(width: AppSpacing.sm),

          Builder(
            builder: (buttonContext) {
              return _HeaderIconButton(
                icon: Icons.person_outline_rounded,
                tooltip: l10n.profile,
                onPressed: () {
                  final box = buttonContext.findRenderObject() as RenderBox;
                  final topLeft = box.localToGlobal(Offset.zero);
                  onProfilePressed(topLeft & box.size);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,

      child: Stack(
        clipBehavior: Clip.none,

        children: [
          Material(
            color: AppColors.surface,

            borderRadius: BorderRadius.circular(AppRadius.lg),

            elevation: 0,

            child: InkWell(
              onTap: onPressed,

              borderRadius: BorderRadius.circular(AppRadius.lg),

              child: Ink(
                width: 46,
                height: 46,

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  color: AppColors.surface,
                ),

                child: Icon(icon, color: AppColors.primary, size: 26),
              ),
            ),
          ),

          // Purple dot for unread notifications
          if (showDot)
            Positioned(
              top: 10,
              right: 11,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
