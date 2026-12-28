import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../buyer/navigation/buyer_navigation_shell.dart';
import '../../common/account/presentation/widgets/account_widgets.dart';
import '../../common/account/presentation/widgets/sign_in_prompt_bar.dart';
import '../../common/auth/presentation/providers/current_user_provider.dart';
import '../listings/presentation/ai_add_part_flow.dart';

/// The seller's tabs: Dashboard, Listings, Orders and Account, with a
/// button in the middle to add a part.
///
/// Logging out, or any account that isn't a seller, goes back to the
/// marketplace: the seller tabs only make sense for a seller.
class SellerNavigationShell extends ConsumerWidget {
  const SellerNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(currentUserProvider.select((user) => user?.role), (_, role) {
      if (role != 'SELLER') context.go(AppRoutes.buyerHome);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: navigationShell,
      bottomNavigationBar: SellerBottomNavigation(
        currentIndex: navigationShell.currentIndex,
        onSelected: _onTabSelected,
      ),
    );
  }
}

class SellerBottomNavigation extends ConsumerWidget {
  const SellerBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  /// Position of the Account tab in the bar.
  static const int accountIndex = 3;

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);

    final items = [
      ShellNavItem(
        label: l10n.sellerNavDashboard,
        icon: Icons.space_dashboard_outlined,
        activeIcon: Icons.space_dashboard_rounded,
      ),
      ShellNavItem(
        label: l10n.sellerNavListings,
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
      ),
      ShellNavItem(
        label: l10n.navOrders,
        icon: Icons.shopping_cart_outlined,
        activeIcon: Icons.shopping_cart_rounded,
      ),
      ShellNavItem(
        label: l10n.navAccount,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        avatar: user == null ? null : ProfileAvatar(user: user, size: 22),
      ),
    ];

    // Same flat bar as the buyer's.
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
                for (var index = 0; index < items.length; index++) ...[
                  // Adding a part sits in the middle, between the tabs.
                  if (index == items.length ~/ 2)
                    Expanded(
                      child: _AddPartButton(
                        label: l10n.sellerNavAddPart,
                        onTap: () => startAiAddPart(context),
                      ),
                    ),
                  Expanded(
                    child: ShellNavButton(
                      item: items[index],
                      selected: index == currentIndex,
                      onTap: () => onSelected(index),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (currentIndex != accountIndex || user == null) return navigation;

    // On the Account tab: add a password (accounts that only log in with an
    // email code).
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [const AddPasswordPromptBar(), navigation],
    );
  }
}

/// The round "+" in the middle of the bar: photographs a part and lets the
/// AI fill in its listing. Typing it all in starts from the Listings tab.
class _AddPartButton extends StatelessWidget {
  const _AddPartButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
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
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.wavePurple],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: AppColors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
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
