import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class BuyerNavigationShell extends StatelessWidget {
  const BuyerNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,

      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: navigationShell,

      bottomNavigationBar: BuyerBottomNavigation(
        currentIndex: navigationShell.currentIndex,

        onSelected: _onTabSelected,
      ),
    );
  }
}

class BuyerBottomNavigation extends StatelessWidget {
  const BuyerBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final items = [
      _NavItem(
        label: l10n.navHome,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),

      _NavItem(
        label: l10n.navSearch,
        icon: Icons.search_rounded,
        activeIcon: Icons.search_rounded,
      ),

      _NavItem(
        label: l10n.navRequests,
        icon: Icons.send_outlined,
        activeIcon: Icons.send_rounded,
      ),

      _NavItem(
        label: l10n.navOrders,
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
      ),

      _NavItem(
        label: l10n.navAccount,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return SafeArea(
      top: false,

      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),

        child: Material(
          color: AppColors.white,

          borderRadius: BorderRadius.circular(30),

          elevation: 5,

          shadowColor: AppColors.primary.withValues(alpha: 0.10),

          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),

            child: Row(
              children: [
                for (int index = 0; index < items.length; index++)
                  Expanded(
                    child: _NavButton(
                      item: items[index],

                      selected: index == currentIndex,

                      onTap: () => onSelected(index),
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

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.darkTeal : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(22),

        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 49),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(
                selected ? item.activeIcon : item.icon,

                color: color,
                size: 25,
              ),

              const SizedBox(height: 3),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),

                child: Text(
                  item.label,

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    color: color,
                    fontSize: 11,

                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
