import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';
import '../../../../../shared/widgets/rating/seller_stars.dart';
import '../../../../buyer/orders/domain/order.dart';
import '../../../../common/account/presentation/widgets/account_widgets.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../../listings/presentation/ai_add_part_flow.dart';
import '../../../registration/domain/seller_application.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../domain/seller_dashboard.dart';
import '../providers/seller_dashboard_providers.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/sales_chart.dart';

/// The seller's home tab: sales, orders to ship, listings and shortcuts.
class SellerDashboardScreen extends ConsumerWidget {
  const SellerDashboardScreen({super.key});

  /// From this width the figures sit in one row and the chart beside its
  /// total.
  static const double wideWidth = 720;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final dashboard = ref.watch(sellerDashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        // The logo sits left so the language pill fits beside the icons on
        // small phones.
        centerTitle: false,
        titleSpacing: 16,
        title: const AppLogo(width: 104),
        actions: [
          const LanguageSelector(compact: true),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l10n.notifications,
            onPressed: () => context.push(AppRoutes.notifications),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            tooltip: l10n.navAccount,
            onPressed: () => context.go(AppRoutes.sellerAccount),
            icon: user == null
                ? const Icon(Icons.person_outline, color: AppColors.textPrimary)
                : ProfileAvatar(user: user, size: 32),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(sellerDashboardProvider.future),
        child: dashboard.when(
          // A new period keeps the old figures up until the new ones come.
          skipLoadingOnReload: true,
          data: (data) => _DashboardBody(data: data),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _LoadFailed(
            onRetry: () => ref.invalidate(sellerDashboardProvider),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.data});

  final SellerDashboard data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= SellerDashboardScreen.wideWidth;
        const gap = SizedBox(height: 12);

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          children: [
            _Hero(data: data, wide: wide),
            if (data.isSample) ...[
              const SizedBox(height: 8),
              Text(
                l10n.sellerDashSampleData,
                style: AppTypography.supporting.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
            if (data.status != SellerStatus.verified) ...[
              gap,
              _VerificationBanner(status: data.status),
            ],
            gap,
            _Figures(data: data, wide: wide),
            gap,
            _SalesCard(sales: data.sales, wide: wide),
            gap,
            _ListingsOverview(listings: data.listings, wide: wide),
            gap,
            _RecentOrders(orders: data.recentOrders, wide: wide),
            gap,
            const _QuickActions(),
            gap,
            _Performance(data: data, wide: wide),
          ],
        );
      },
    );
  }
}

/// Opens the verification step the seller is at.
void _openVerification(BuildContext context, SellerStatus status) {
  context.push(
    status == SellerStatus.draft
        ? AppRoutes.sellerVerification
        : AppRoutes.sellerStatus,
  );
}

// ---------------------------------------------------------------------------
// Hero: title, the business and its verification

class _Hero extends StatelessWidget {
  const _Hero({required this.data, required this.wide});

  final SellerDashboard data;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.wavePurple],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // As in the design: the title and the business card take the
            // left half, the parts picture the right side from top to bottom.
            final width = constraints.maxWidth;
            final pictureWidth = width * (wide ? 0.5 : 0.56);
            // Very small phones give the card a little more room so the
            // verification label still reads in full.
            final leftWidth = width * (wide ? 0.5 : (width < 360 ? 0.7 : 0.62));

            return Stack(
              children: [
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: pictureWidth,
                  child: ShaderMask(
                    // Fades into the background on the card's side.
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Colors.transparent, Colors.black],
                      stops: [0, 0.28],
                    ).createShader(bounds),
                    child: Image.asset(
                      SellerAssets.dashboardHero,
                      fit: BoxFit.cover,
                      // The parts sit right of centre in the picture.
                      alignment: const Alignment(0.35, 0),
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 0, 18),
                  child: SizedBox(
                    width: leftWidth - 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _title(context, l10n),
                        const SizedBox(height: 14),
                        _BusinessCard(data: data),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _title(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // One line, as in the design: shrinks a little on small phones.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l10n.sellerDashTitleLead} '),
                TextSpan(
                  text: l10n.sellerDashTitleAccent,
                  style: const TextStyle(color: AppColors.accent),
                ),
              ],
            ),
            style: AppTypography.hero.copyWith(
              fontSize: wide ? 30 : 23,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: AppColors.white,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          l10n.sellerDashSubtitle,
          style: AppTypography.supporting.copyWith(color: AppColors.white),
        ),
      ],
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({required this.data});

  final SellerDashboard data;

  @override
  Widget build(BuildContext context) {
    final rating = data.rating;

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: data.status == SellerStatus.verified
            ? () => context.go(AppRoutes.sellerAccount)
            : () => _openVerification(context, data.status),
        // Compact: it shares the hero with the parts picture.
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 9, 4, 9),
          child: Row(
            children: [
              const IconTile(
                icon: Icons.storefront_outlined,
                color: AppColors.darkPurple,
                background: AppColors.lavender,
                size: 34,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.businessName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _VerificationPill(status: data.status),
                    if (rating != null) ...[
                      const SizedBox(height: 4),
                      // Shrinks rather than overflowing the narrow card.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: SellerStars(
                          rating: rating.average,
                          count: rating.count,
                          size: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationPill extends StatelessWidget {
  const _VerificationPill({required this.status});

  final SellerStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, icon, color, background) = switch (status) {
      SellerStatus.verified => (
        l10n.sellerDashVerified,
        Icons.check_rounded,
        AppColors.darkTeal,
        AppColors.mint,
      ),
      SellerStatus.submitted || SellerStatus.underReview => (
        l10n.sellerDashVerificationPending,
        Icons.schedule_rounded,
        SellerColors.amber,
        SellerColors.amberSoft,
      ),
      SellerStatus.rejected => (
        l10n.sellerDashVerificationRejected,
        Icons.error_outline_rounded,
        SellerColors.red,
        SellerColors.redSoft,
      ),
      SellerStatus.draft => (
        l10n.sellerDashVerificationDraft,
        Icons.edit_note_rounded,
        AppColors.darkPurple,
        AppColors.lavender,
      ),
    };
    return DashboardPill(
      label: label,
      icon: icon,
      color: color,
      background: background,
      shrinkToFit: true,
    );
  }
}

/// Until the business is verified, its parts can't be sold.
class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.status});

  final SellerStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DashboardCard(
      color: AppColors.lavender,
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: AppColors.darkPurple,
            size: 28,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerDashNotVerifiedBody,
                  style: AppTypography.supporting.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => _openVerification(context, status),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.darkPurple,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    l10n.sellerDashSeeVerification,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The four figures

class _Figures extends StatelessWidget {
  const _Figures({required this.data, required this.wide});

  final SellerDashboard data;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final todayChange = data.todayChange;

    return EqualGrid(
      columns: wide ? 4 : 2,
      children: [
        _Figure(
          title: l10n.sellerDashTodaySales,
          value: formatMoney(data.todaySalesCents, language),
          icon: Icons.payments_outlined,
          green: true,
          change: todayChange == null ? null : ChangePill(change: todayChange),
          changeLabel: todayChange == null
              ? null
              : '${formatChange(todayChange, language)} '
                    '${l10n.sellerDashVsYesterday}',
        ),
        _Figure(
          title: l10n.sellerDashTotalOrders,
          value: '${data.totalOrders}',
          icon: Icons.shopping_cart_outlined,
          green: false,
          onTap: () => context.go(AppRoutes.sellerOrders),
        ),
        _Figure(
          title: l10n.sellerDashOnSale,
          value: '${data.listings.published}',
          icon: Icons.widgets_outlined,
          green: false,
          onTap: () => context.go(AppRoutes.sellerListings),
        ),
        _Figure(
          title: l10n.sellerDashToShip,
          value: '${data.ordersToShip}',
          icon: Icons.assignment_outlined,
          green: true,
          onTap: () => context.go(AppRoutes.sellerOrders),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.title,
    required this.value,
    required this.icon,
    required this.green,
    this.change,
    this.changeLabel,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool green;
  final Widget? change;

  /// How [change] is read out.
  final String? changeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = DashboardCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: icon,
            color: green ? AppColors.darkTeal : AppColors.darkPurple,
            background: green ? AppColors.mint : AppColors.lavender,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (change != null) ...[
                  const SizedBox(height: 5),
                  Semantics(
                    label: changeLabel,
                    excludeSemantics: true,
                    child: change,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sales summary and chart

class _SalesCard extends ConsumerWidget {
  const _SalesCard({required this.sales, required this.wide});

  final SalesSummary sales;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final period = ref.watch(dashboardPeriodProvider);
    final change = sales.change;
    final periodLabel = switch (sales.period) {
      DashboardPeriod.sevenDays => l10n.sellerDashLast7Days,
      DashboardPeriod.fourWeeks => l10n.sellerDashLast4Weeks,
    };
    final total = formatMoney(sales.totalCents, language);

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sellerDashTotalRevenue,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            total,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (change != null) ...[
          const SizedBox(height: 5),
          ChangePill(
            change: change,
            suffix: switch (sales.period) {
              DashboardPeriod.sevenDays => l10n.sellerDashVsPrevious7Days,
              DashboardPeriod.fourWeeks => l10n.sellerDashVsPrevious4Weeks,
            },
          ),
        ],
      ],
    );
    final chart = SalesChart(
      buckets: sales.buckets,
      period: sales.period,
      semanticLabel: l10n.sellerDashChartLabel(periodLabel, total),
    );

    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: l10n.sellerDashSalesSummary,
            trailing: _PeriodMenu(
              value: period,
              onChanged: ref.read(dashboardPeriodProvider.notifier).select,
            ),
          ),
          const SizedBox(height: 10),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: summary),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: chart),
              ],
            )
          else ...[
            summary,
            const SizedBox(height: 14),
            chart,
          ],
        ],
      ),
    );
  }
}

class _PeriodMenu extends StatelessWidget {
  const _PeriodMenu({required this.value, required this.onChanged});

  final DashboardPeriod value;
  final ValueChanged<DashboardPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        // As wide as the longest choice, but never wider than the line:
        // a long label is cut short instead of overflowing.
        child: IntrinsicWidth(
          child: DropdownButton<DashboardPeriod>(
            value: value,
            isDense: true,
            isExpanded: true,
            borderRadius: BorderRadius.circular(12),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            items: [
              for (final (period, label) in [
                (DashboardPeriod.sevenDays, l10n.sellerDashLast7Days),
                (DashboardPeriod.fourWeeks, l10n.sellerDashLast4Weeks),
              ])
                DropdownMenuItem(
                  value: period,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (period) {
              if (period != null) onChanged(period);
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Listings by status

class _ListingsOverview extends StatelessWidget {
  const _ListingsOverview({required this.listings, required this.wide});

  final ListingCounts listings;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DashboardCard(
      child: Column(
        children: [
          SectionHeading(
            title: l10n.sellerDashListingsOverview,
            link: l10n.sellerDashViewListings,
            onLink: () => context.go(AppRoutes.sellerListings),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) => EqualGrid(
              columns: constraints.maxWidth >= 520 ? 4 : 2,
              children: [
                _Count(
                  label: l10n.sellerDashListingsOnSale,
                  value: listings.published,
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.darkTeal,
                ),
                _Count(
                  label: l10n.sellerDashListingsReserved,
                  value: listings.reserved,
                  icon: Icons.schedule_rounded,
                  color: AppColors.warning,
                ),
                _Count(
                  label: l10n.sellerDashListingsSold,
                  value: listings.sold,
                  icon: Icons.sell_outlined,
                  color: AppColors.darkPurple,
                ),
                _Count(
                  label: l10n.sellerDashListingsDrafts,
                  value: listings.drafts,
                  icon: Icons.description_outlined,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconTile(
          icon: icon,
          color: color,
          background: color.withValues(alpha: 0.1),
          size: 38,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Recent orders

class _RecentOrders extends StatelessWidget {
  const _RecentOrders({required this.orders, required this.wide});

  final List<DashboardOrder> orders;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: l10n.sellerDashRecentOrders,
            link: orders.isEmpty ? null : l10n.sellerDashViewAllOrders,
            onLink: () => context.go(AppRoutes.sellerOrders),
          ),
          const SizedBox(height: 6),
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.sellerDashNoOrders,
                style: AppTypography.supporting.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          for (final order in orders)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _OrderRow(order: order, wide: wide),
            ),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.wide});

  final DashboardOrder order;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final vehicle = order.vehicle ?? '';
    final item = order.itemName == null
        ? null
        : vehicle.isEmpty
        ? order.itemName!
        : '${order.itemName} ($vehicle)';
    final status = _OrderStatusPill(status: order.status);
    final amount = Text(
      formatMoney(order.totalCents, language),
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        // The order's own screen comes with the seller's Orders tab.
        onTap: () => context.go(AppRoutes.sellerOrders),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              _OrderPicture(order: order),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Narrow: the amount on the first line, so the row
                    // keeps room for the part and the buyer.
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '#${order.orderNumber}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!wide) ...[
                          const SizedBox(width: 6),
                          // Shrinks rather than overflow with large text.
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: amount,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (item != null)
                      Text(
                        item,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textBody,
                        ),
                      ),
                    if (order.itemCount > 1)
                      Text(
                        l10n.sellerDashMoreParts(order.itemCount - 1),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            order.buyerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!wide) ...[const SizedBox(height: 5), status],
                  ],
                ),
              ),
              if (wide) ...[
                status,
                const SizedBox(width: 14),
                amount,
                const SizedBox(width: 6),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderPicture extends StatelessWidget {
  const _OrderPicture({required this.order});

  final DashboardOrder order;

  @override
  Widget build(BuildContext context) {
    const fallback = Center(
      child: Icon(
        Icons.inventory_2_outlined,
        color: AppColors.secondary,
        size: 26,
      ),
    );
    final url = order.imageUrl;
    final asset = order.imageAsset;
    final Widget picture;
    if (url != null && url.isNotEmpty) {
      picture = Image.network(
        resolveMediaUrl(url),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback,
      );
    } else if (asset != null) {
      picture = Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      picture = fallback;
    }

    return Container(
      width: 56,
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ExcludeSemantics(child: picture),
    );
  }
}

class _OrderStatusPill extends StatelessWidget {
  const _OrderStatusPill({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, icon, color, background) = switch (status) {
      OrderStatus.placed => (
        l10n.sellerDashAwaitingPayment,
        Icons.hourglass_empty_rounded,
        AppColors.darkPurple,
        AppColors.lavender,
      ),
      // Paid: the seller's move.
      OrderStatus.confirmed => (
        l10n.sellerDashToShip,
        Icons.schedule_rounded,
        SellerColors.amber,
        SellerColors.amberSoft,
      ),
      OrderStatus.shipped => (
        l10n.orderStatusShipped,
        Icons.local_shipping_outlined,
        AppColors.darkTeal,
        AppColors.mint,
      ),
      OrderStatus.delivered => (
        l10n.orderStatusDelivered,
        Icons.check_rounded,
        SellerColors.green,
        SellerColors.greenSoft,
      ),
      OrderStatus.cancelled => (
        l10n.orderStatusCancelled,
        Icons.close_rounded,
        SellerColors.red,
        SellerColors.redSoft,
      ),
    };
    return DashboardPill(
      label: label,
      icon: icon,
      color: color,
      background: background,
    );
  }
}

// ---------------------------------------------------------------------------
// Quick actions

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(title: l10n.sellerDashQuickActions),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) => EqualGrid(
              columns: constraints.maxWidth >= 330 ? 4 : 2,
              spacing: 8,
              children: [
                _Action(
                  label: l10n.sellerDashAddPart,
                  icon: Icons.add_circle_outline_rounded,
                  highlighted: true,
                  onTap: () => startAddPart(context),
                ),
                _Action(
                  label: l10n.sellerDashManageListings,
                  icon: Icons.inventory_2_outlined,
                  onTap: () => context.go(AppRoutes.sellerListings),
                ),
                _Action(
                  label: l10n.navOrders,
                  icon: Icons.shopping_cart_outlined,
                  onTap: () => context.go(AppRoutes.sellerOrders),
                ),
                _Action(
                  label: l10n.sellerPayoutsTitle,
                  icon: Icons.payments_outlined,
                  onTap: () => context.push(AppRoutes.sellerPayouts),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// The main action, in mint.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.mint : AppColors.background,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 28,
                color: highlighted ? AppColors.darkTeal : AppColors.darkPurple,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top category and the week

class _Performance extends StatelessWidget {
  const _Performance({required this.data, required this.wide});

  final SellerDashboard data;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final category = data.topCategory;
    final weekChange = data.week.change;

    final top = DashboardCard(
      color: AppColors.lavender,
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_outlined,
            color: AppColors.secondary,
            size: 30,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerDashTopCategory,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                if (category == null)
                  Text(
                    l10n.sellerDashNoTopCategory,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  )
                else ...[
                  Text(
                    category.name(language),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textBody,
                    ),
                  ),
                  Text(
                    l10n.sellerDashSoldThisWeek(category.sold),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (category != null && category.imageSlug.isNotEmpty)
            Image.asset(
              'assets/images/categories/${category.imageSlug}.png',
              width: 58,
              height: 58,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
        ],
      ),
    );

    final week = DashboardCard(
      child: Row(
        children: [
          const Icon(
            Icons.trending_up_rounded,
            color: AppColors.darkTeal,
            size: 30,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerDashThisWeek,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                if (weekChange == null)
                  Text(
                    l10n.sellerDashNoComparison,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                else ...[
                  ChangePill(change: weekChange),
                  const SizedBox(height: 3),
                  Text(
                    l10n.sellerDashVsLastWeek,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (!wide) return Column(children: [top, const SizedBox(height: 10), week]);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: top),
          const SizedBox(width: 10),
          Expanded(child: week),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Scrollable, so pulling down retries too.
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(
          Icons.cloud_off_rounded,
          size: 48,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.sellerDashLoadFailed,
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(
            onPressed: onRetry,
            child: Text(l10n.sellerRetry),
          ),
        ),
      ],
    );
  }
}
