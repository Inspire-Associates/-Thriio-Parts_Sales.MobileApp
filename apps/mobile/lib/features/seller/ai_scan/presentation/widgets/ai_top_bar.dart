import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import 'ai_analysis_art.dart';

/// Back, the centred logo, notifications and cart, on the AI screens.
class AiTopBar extends StatelessWidget {
  const AiTopBar({
    super.key,
    required this.logo,
    this.onBack,
    this.onNotifications,
    this.onCart,
    this.cartCount = 0,
    this.hasNotifications = false,
  });

  final Widget logo;
  final VoidCallback? onBack;
  final VoidCallback? onNotifications;
  final VoidCallback? onCart;
  final int cartCount;

  /// The dot on the bell.
  final bool hasNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        _TopButton(
          icon: Icons.arrow_back_rounded,
          tooltip: l10n.back,
          onPressed: onBack,
        ),
        // As wide as the second button on the right: the logo stays centred.
        const SizedBox(width: 54),
        Expanded(
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: logo),
          ),
        ),
        _TopButton(
          icon: Icons.notifications_none_rounded,
          tooltip: l10n.notifications,
          onPressed: onNotifications,
          badge: hasNotifications
              ? const CircleAvatar(
                  radius: 3.5,
                  backgroundColor: AiColors.violet,
                )
              : null,
          badgeInset: 7,
        ),
        const SizedBox(width: 10),
        _TopButton(
          icon: Icons.shopping_cart_outlined,
          tooltip: cartCount == 0 ? l10n.cart : l10n.cartWithCount(cartCount),
          onPressed: onCart,
          badge: cartCount == 0
              ? null
              : Container(
                  constraints: const BoxConstraints(minWidth: 17),
                  height: 17,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF05D3D3),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    cartCount > 99 ? '99+' : '$cartCount',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      height: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
          badgeInset: -4,
        ),
      ],
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
    this.badgeInset = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Widget? badge;

  /// From the top right corner.
  final double badgeInset;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            elevation: 3,
            shadowColor: AiColors.violet.withValues(alpha: 0.25),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(11),
              child: SizedBox.square(
                dimension: 44,
                child: Icon(icon, color: AiColors.navy, size: 22),
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: badgeInset,
              right: badgeInset,
              child: IgnorePointer(child: badge),
            ),
        ],
      ),
    );
  }
}
