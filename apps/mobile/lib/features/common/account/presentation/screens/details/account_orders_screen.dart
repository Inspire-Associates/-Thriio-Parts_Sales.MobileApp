import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../../app/router/app_routes.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_radius.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../../../shared/utilities/price_formatter.dart';
import '../../../../../../shared/widgets/rating/seller_stars.dart';
import '../../../../../buyer/orders/domain/order.dart';
import '../../../../../buyer/orders/presentation/providers/orders_providers.dart';
import '../../../../auth/presentation/providers/current_user_provider.dart';
import 'account_empty_screen.dart';

/// Order history, one tab per status. Orders are kept with the account, so
/// they come back after logging out and in again.
class AccountOrdersScreen extends ConsumerWidget {
  const AccountOrdersScreen({
    super.key,
    required this.title,
    this.initialIndex = 0,
  });

  final String title;

  /// 0 = All, then To pay, To ship, Shipped, To review, Returns.
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isGuest = ref.watch(currentUserProvider) == null;
    final orders = ref.watch(ordersProvider);

    // Payment isn't built yet, so nothing waits to be paid: a placed order
    // waits to ship.
    final tabs = <(String, IconData, String, bool Function(Order))>[
      (
        l10n.accountAllOrders,
        Icons.receipt_outlined,
        l10n.accountEmptyOrders,
        (_) => true,
      ),
      (
        l10n.accountToPay,
        Icons.credit_card_outlined,
        l10n.accountEmptyToPay,
        (_) => false,
      ),
      (
        l10n.accountToShip,
        Icons.inventory_2_outlined,
        l10n.accountEmptyToShip,
        (o) =>
            o.status == OrderStatus.placed || o.status == OrderStatus.confirmed,
      ),
      (
        l10n.accountShipped,
        Icons.local_shipping_outlined,
        l10n.accountEmptyShipped,
        (o) => o.status == OrderStatus.shipped,
      ),
      (
        l10n.accountToReview,
        Icons.rate_review_outlined,
        l10n.accountEmptyToReview,
        (o) => o.canReview,
      ),
      (
        l10n.accountReturns,
        Icons.assignment_return_outlined,
        l10n.accountEmptyReturns,
        (_) => false,
      ),
    ];

    Widget tabBody((String, IconData, String, bool Function(Order)) tab) {
      if (isGuest) {
        return _GuestOrders(onLogin: () => context.push(AppRoutes.login));
      }
      return switch (orders) {
        AsyncData(:final value) => () {
          final shown = value.where(tab.$4).toList();
          if (shown.isEmpty) {
            return AccountEmptyState(icon: tab.$2, message: tab.$3);
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(ordersProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: shown.length,
              itemBuilder: (context, index) => _OrderCard(order: shown[index]),
            ),
          );
        }(),
        AsyncError() => AccountEmptyState(
          icon: Icons.cloud_off_rounded,
          message: l10n.authNetworkError,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
    }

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
        body: TabBarView(children: [for (final tab in tabs) tabBody(tab)]),
      ),
    );
  }
}

class _GuestOrders extends StatelessWidget {
  const _GuestOrders({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: AppColors.secondary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.ordersGuest,
              textAlign: TextAlign.center,
              style: AppTypography.cardHeading,
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onLogin, child: Text(l10n.login)),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final date = DateFormat.yMMMd(locale.toLanguageTag())
        .format(order.createdAt);
    final total = PriceFormatter.format(
      priceInCents: order.totalCents,
      languageCode: locale.languageCode,
    );

    final status = switch (order.status) {
      OrderStatus.placed => l10n.orderStatusPlaced,
      OrderStatus.confirmed => l10n.orderStatusConfirmed,
      OrderStatus.shipped => l10n.orderStatusShipped,
      OrderStatus.delivered => l10n.orderStatusDelivered,
      OrderStatus.cancelled => l10n.orderStatusCancelled,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.orderNumber,
                  style: AppTypography.cardHeading,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: AppColors.darkTeal,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(date, style: AppTypography.supporting),
          const SizedBox(height: 8),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                '${item.quantity} × ${item.name}',
                style: AppTypography.body,
              ),
            ),
          const SizedBox(height: 6),
          if (order.sellerName case final seller?) ...[
            Text(l10n.orderSoldBy(seller), style: AppTypography.supporting),
            const SizedBox(height: 2),
          ],
          Text(
            l10n.orderDeliverTo(order.deliveryAddress.singleLine),
            style: AppTypography.supporting,
          ),
          if (order.review case final review?) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.reviewYours,
                    style: AppTypography.supporting,
                  ),
                ),
                const SizedBox(width: 6),
                for (var star = 1; star <= 5; star++)
                  Icon(
                    star <= review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 18,
                    color: starColor,
                  ),
              ],
            ),
          ] else if (order.canReview) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _ReviewDialog(order: order),
                ),
                icon: const Icon(Icons.star_outline_rounded, color: starColor),
                label: Text(l10n.reviewRateSeller),
              ),
            ),
          ],
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.orderItems(order.itemCount),
                  style: AppTypography.supporting,
                ),
              ),
              Text(total, style: AppTypography.cardHeading),
            ],
          ),
        ],
      ),
    );
  }
}

/// 1 to 5 stars for the seller, and a few words if wanted. Sent once.
class _ReviewDialog extends ConsumerStatefulWidget {
  const _ReviewDialog({required this.order});

  final Order order;

  @override
  ConsumerState<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends ConsumerState<_ReviewDialog> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await ref
          .read(ordersRepositoryProvider)
          .reviewSeller(widget.order.id, _rating, comment: _comment.text);
      ref.invalidate(ordersProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        l10n.reviewTitle(widget.order.sellerName ?? ''),
        style: AppTypography.cardHeading.copyWith(fontSize: 17),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: StarPicker(
                  value: _rating,
                  onChanged: _sending
                      ? (_) {}
                      : (star) => setState(() => _rating = star),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _comment,
              enabled: !_sending,
              maxLength: 1000,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(
                hintText: l10n.reviewCommentHint,
                border: const OutlineInputBorder(),
              ),
            ),
            if (_failed)
              Text(
                l10n.reviewFailed,
                style: AppTypography.supporting.copyWith(
                  color: AppColors.error,
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _rating == 0 || _sending ? null : _send,
          child: Text(l10n.reviewSend),
        ),
      ],
    );
  }
}
