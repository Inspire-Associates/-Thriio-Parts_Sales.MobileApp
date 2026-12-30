import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import 'ai_analysis_art.dart';

/// Back and the centred logo, on the AI screens. The bell and the cart only
/// show on a screen that says what they do.
class AiTopBar extends StatelessWidget {
  const AiTopBar({
    super.key,
    required this.logo,
    this.onBack,
    this.onNotifications,
    this.onCart,
    this.cartCount = 0,
  });

  final Widget logo;
  final VoidCallback? onBack;
  final VoidCallback? onNotifications;
  final VoidCallback? onCart;
  final int cartCount;

  /// The same bar, with a page's own way back.
  AiTopBar withBack(VoidCallback onBack) => AiTopBar(
    logo: logo,
    onBack: onBack,
    onNotifications: onNotifications,
    onCart: onCart,
    cartCount: cartCount,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = [
      if (onNotifications != null)
        _TopButton(
          icon: Icons.notifications_none_rounded,
          tooltip: l10n.notifications,
          onPressed: onNotifications,
        ),
      if (onCart != null)
        Badge(
          isLabelVisible: cartCount > 0,
          label: Text(cartCount > 99 ? '99+' : '$cartCount'),
          backgroundColor: const Color(0xFF05D3D3),
          child: _TopButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: cartCount == 0 ? l10n.cart : l10n.cartWithCount(cartCount),
            onPressed: onCart,
          ),
        ),
    ];
    return Row(
      spacing: 10,
      children: [
        _TopButton(
          icon: Icons.arrow_back_rounded,
          tooltip: l10n.back,
          onPressed: onBack,
        ),
        // As wide as a second button on the right: the logo stays centred.
        if (actions.length > 1) const SizedBox(width: 44),
        Expanded(
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: logo),
          ),
        ),
        ...actions,
        if (actions.isEmpty) const SizedBox(width: 44),
      ],
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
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
    );
  }
}
