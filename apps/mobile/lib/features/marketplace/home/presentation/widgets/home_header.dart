import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';

/// Top bar: Thriio logo on the left; language, notifications and the cart
/// (when [showCart] is true) on the right. The profile lives in the Account
/// tab.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.hasUnreadNotifications,
    required this.showCart,
    required this.cartItemCount,
    required this.onNotificationsPressed,
    required this.onCartPressed,
  });

  final bool hasUnreadNotifications;
  final bool showCart;
  final int cartItemCount;
  final VoidCallback onNotificationsPressed;
  final VoidCallback onCartPressed;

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
          HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: l10n.notifications,
            onPressed: onNotificationsPressed,
            badge: hasUnreadNotifications ? const HeaderDot() : null,
          ),
          if (showCart) ...[
            const SizedBox(width: AppSpacing.sm),
            HeaderIconButton(
              icon: Icons.shopping_cart_outlined,
              tooltip: cartItemCount == 0
                  ? l10n.cart
                  : l10n.cartWithCount(cartItemCount),
              onPressed: onCartPressed,
              badge: cartItemCount > 0 ? HeaderCountBadge(cartItemCount) : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// White rounded icon button of the top bars, with an optional badge.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Widget? badge;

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
          if (badge != null)
            Positioned(
              top: 3,
              right: 3,
              child: IgnorePointer(child: ExcludeSemantics(child: badge)),
            ),
        ],
      ),
    );
  }
}

/// Purple dot for unread notifications.
class HeaderDot extends StatelessWidget {
  const HeaderDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      margin: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 1.5),
      ),
    );
  }
}

class HeaderCountBadge extends StatelessWidget {
  const HeaderCountBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 19),
      height: 19,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.darkPurple,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surface, width: 1.5),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textScaler: TextScaler.noScaling,
        style: AppTypography.button.copyWith(
          color: AppColors.white,
          fontSize: 10,
          height: 1,
        ),
      ),
    );
  }
}
