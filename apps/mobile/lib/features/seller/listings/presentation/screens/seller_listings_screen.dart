import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart';
import '../../domain/seller_listing.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_widgets.dart';

/// The Listings tab: every part the seller has written, by state.
class SellerListingsScreen extends ConsumerStatefulWidget {
  const SellerListingsScreen({super.key});

  @override
  ConsumerState<SellerListingsScreen> createState() =>
      _SellerListingsScreenState();
}

class _SellerListingsScreenState extends ConsumerState<SellerListingsScreen> {
  /// Null shows them all.
  ListingStatus? _filter;

  /// The order of the filter chips.
  static const _filters = [
    ListingStatus.published,
    ListingStatus.draft,
    ListingStatus.reserved,
    ListingStatus.sold,
    ListingStatus.archived,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listings = ref.watch(sellerListingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 16,
        title: Text(
          l10n.sellerListingsTitle,
          style: AppTypography.sectionHeading.copyWith(fontSize: 22),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.sellerNewListing),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(l10n.sellerNavAddPart),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(sellerListingsProvider.future),
        child: listings.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _Message(
            icon: Icons.cloud_off_rounded,
            title: l10n.sellerListingsLoadFailed,
            action: OutlinedButton(
              onPressed: () => ref.invalidate(sellerListingsProvider),
              child: Text(l10n.sellerRetry),
            ),
          ),
          data: (all) {
            if (all.isEmpty) {
              return _Message(
                icon: Icons.inventory_2_outlined,
                title: l10n.sellerListingsEmpty,
                body: l10n.sellerListingsEmptyBody,
                action: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.sellerNewListing),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.sellerDashAddPart),
                ),
              );
            }

            final counts = <ListingStatus, int>{};
            for (final listing in all) {
              counts.update(listing.status, (n) => n + 1, ifAbsent: () => 1);
            }
            final shown = [
              for (final listing in all)
                if (_filter == null || listing.status == _filter) listing,
            ];

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              children: [
                Text(
                  l10n.sellerListingsSubtitle,
                  style: AppTypography.supporting.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: l10n.sellerListingsFilterAll,
                        count: all.length,
                        selected: _filter == null,
                        onTap: () => setState(() => _filter = null),
                      ),
                      for (final status in _filters)
                        if (counts[status] case final count?)
                          _FilterChip(
                            label: listingStatusLabel(l10n, status),
                            count: count,
                            selected: _filter == status,
                            onTap: () => setState(() => _filter = status),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final listing in shown) ...[
                  _ListingCard(listing: listing),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label · $count'),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing});

  final SellerListing listing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final missing = listing.isDraft ? listing.missing.length : 0;
    final price = listing.priceCents;

    return DashboardCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push(AppRoutes.sellerListing(listing.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListingPicture(photo: listing.cover),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      price == null
                          ? l10n.sellerListingsNoPrice
                          : formatMoney(price, lang),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: price == null
                            ? AppColors.textSecondary
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ListingStatusPill(status: listing.status),
                        if (listing.isDraft)
                          Text(
                            missing == 0
                                ? l10n.sellerListingsReady
                                : l10n.sellerListingsToFinish(missing),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: missing == 0
                                  ? AppColors.darkTeal
                                  : AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty, or failed to load: centred, and still pull-to-refresh.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 72, 32, 32),
      children: [
        Icon(icon, size: 56, color: AppColors.textSecondary),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.sectionHeading.copyWith(fontSize: 18),
        ),
        if (body != null) ...[
          const SizedBox(height: 6),
          Text(
            body!,
            textAlign: TextAlign.center,
            style: AppTypography.supporting.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: 18),
          Center(child: action),
        ],
      ],
    );
  }
}
