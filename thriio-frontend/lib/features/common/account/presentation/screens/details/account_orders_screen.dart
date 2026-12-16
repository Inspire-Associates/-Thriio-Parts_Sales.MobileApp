import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import 'account_empty_screen.dart';

/// Order history, one tab per status. There is no orders API yet, so every
/// tab shows its empty state.
class AccountOrdersScreen extends StatelessWidget {
  const AccountOrdersScreen({
    super.key,
    required this.title,
    this.initialIndex = 0,
  });

  final String title;

  /// 0 = All, then To pay, To ship, Shipped, To review, Returns.
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final tabs = [
      (l10n.accountAllOrders, Icons.receipt_outlined, l10n.accountEmptyOrders),
      (l10n.accountToPay, Icons.credit_card_outlined, l10n.accountEmptyToPay),
      (l10n.accountToShip, Icons.inventory_2_outlined, l10n.accountEmptyToShip),
      (
        l10n.accountShipped,
        Icons.local_shipping_outlined,
        l10n.accountEmptyShipped,
      ),
      (
        l10n.accountToReview,
        Icons.rate_review_outlined,
        l10n.accountEmptyToReview,
      ),
      (
        l10n.accountReturns,
        Icons.assignment_return_outlined,
        l10n.accountEmptyReturns,
      ),
    ];

    return DefaultTabController(
      length: tabs.length,
      initialIndex: initialIndex,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(title),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelStyle: AppTypography.navigation.copyWith(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: AppTypography.navigation,
            labelColor: AppColors.darkTeal,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.darkTeal,
            tabs: [for (final tab in tabs) Tab(text: tab.$1)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final tab in tabs)
              AccountEmptyState(icon: tab.$2, message: tab.$3),
          ],
        ),
      ),
    );
  }
}
