import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/account/presentation/widgets/account_widgets.dart';
import '../../common/account/presentation/widgets/sign_in_prompt_bar.dart';
import '../../common/auth/presentation/providers/current_user_provider.dart';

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

class BuyerBottomNavigation extends ConsumerWidget {
  const BuyerBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  /// Position of the Account tab in the bar.
  static const int accountIndex = 4;

  final int currentIndex;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);

    final items = [
      ShellNavItem(
        label: l10n.navHome,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),

      ShellNavItem(
        label: l10n.navSearch,
        icon: Icons.search_rounded,
        activeIcon: Icons.search_rounded,
      ),

      ShellNavItem(
        label: l10n.navRequests,
        icon: Icons.send_outlined,
        activeIcon: Icons.send_rounded,
      ),

      ShellNavItem(
        label: l10n.navOrders,
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
      ),

      ShellNavItem(
        label: l10n.navAccount,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        avatar: user == null ? null : ProfileAvatar(user: user, size: 22),
      ),
    ];

    // Flat bar: full width, attached to the bottom edge, thin top line.
    final navigation = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),

      child: SafeArea(
        top: false,

        child: Material(
          color: AppColors.white,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),

            child: Row(
              children: [
                for (int index = 0; index < items.length; index++)
                  Expanded(
                    child: ShellNavButton(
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

    if (currentIndex != accountIndex) return navigation;

    // On the Account tab: sign in (guests) or add a password (accounts that
    // only log in with an email code).
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (user == null)
          const SignInPromptBar()
        else
          const AddPasswordPromptBar(),
        navigation,
      ],
    );
  }
}

/// A tab of a bottom bar (buyer or seller).
class ShellNavItem {
  const ShellNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.avatar,
  });

  /// Replaces the icon when set.
  final Widget? avatar;

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// One tab of a bottom bar: icon (or avatar) and label.
class ShellNavButton extends StatelessWidget {
  const ShellNavButton({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ShellNavItem item;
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
              if (item.avatar case final avatar?)
                // Ring in the tab colour when the Account tab is open.
                Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? color : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: avatar,
                )
              else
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
