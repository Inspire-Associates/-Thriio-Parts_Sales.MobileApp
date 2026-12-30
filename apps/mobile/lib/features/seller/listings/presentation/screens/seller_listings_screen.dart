import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../../app/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../ai_scan/presentation/widgets/ai_analysis_art.dart';
import '../../../ai_scan/presentation/widgets/ai_results_widgets.dart';
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../../dashboard/presentation/providers/seller_dashboard_providers.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart'
    show formatMoney;
import '../../../registration/presentation/widgets/seller_ui.dart'
    show SellerColors;
import '../../data/seller_listings_repository.dart';
import '../../domain/seller_listing.dart';
import '../ai_add_part_flow.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/inventory_filter_sheet.dart';
import '../widgets/listing_pickers.dart' show foldListingText;
import '../widgets/listing_widgets.dart';

const _page = Color(0xFFFCFBFF);
const _assets = 'assets/images/my_inventory';

/// What can be done with a listing from its "…" button.
enum _ListingAction { view, edit, publish, unpublish, archive }

/// "My Inventory", the Listings tab: every part the seller has written, to
/// search, filter, and take off sale.
class SellerListingsScreen extends ConsumerStatefulWidget {
  const SellerListingsScreen({super.key, required this.topBar});

  /// Its back button is replaced by this page's own.
  final AiTopBar topBar;

  @override
  ConsumerState<SellerListingsScreen> createState() =>
      _SellerListingsScreenState();
}

class _SellerListingsScreenState extends ConsumerState<SellerListingsScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  /// Null shows them all.
  ListingStatus? _status;
  var _filter = const InventoryFilter();

  /// The listing an action is running on.
  String? _busyId;

  /// Always there, as in the design; the others only when there are some.
  static const _mainStatuses = [
    ListingStatus.published,
    ListingStatus.draft,
    ListingStatus.sold,
  ];
  static const _otherStatuses = [
    ListingStatus.reserved,
    ListingStatus.archived,
  ];

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.sellerDashboard);
    }
  }

  // ---- what is shown

  /// Every word is in the name or the brand, or the text is in the part
  /// number, however either is spaced.
  bool _found(SellerListing listing) {
    final query = foldListingText(_search.text.trim());
    if (query.isEmpty) return true;
    String plain(String text) =>
        foldListingText(text).replaceAll(RegExp('[^a-z0-9]'), '');
    final number = plain(query);
    if (number.isNotEmpty && plain(listing.oemNumber ?? '').contains(number)) {
      return true;
    }
    final text = foldListingText('${listing.title} ${listing.brand ?? ''}');
    return query.split(RegExp(r'\s+')).every(text.contains);
  }

  List<SellerListing> _shown(
    List<SellerListing> all,
    ListingStatus? status, [
    InventoryFilter? filter,
  ]) => (filter ?? _filter).apply([
    for (final listing in all)
      if ((status == null || listing.status == status) && _found(listing))
        listing,
  ]);

  void _setFilter(InventoryFilter filter) {
    setState(() => _filter = filter);
    // The first of the new order, not the middle of it.
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _openFilter(List<SellerListing> all, ListingStatus? status) {
    FocusManager.instance.primaryFocus?.unfocus();
    showInventoryFilter(
      context,
      current: _filter,
      onChanged: _setFilter,
      countOf: (filter) => _shown(all, status, filter).length,
    );
  }

  void _showAll() => setState(() {
    _search.clear();
    _status = null;
    _filter = InventoryFilter(sort: _filter.sort);
  });

  // ---- actions

  Future<void> _act(SellerListing listing, _ListingAction action) async {
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case _ListingAction.view:
        // One that can't be changed is only shown by the editor's page.
        context.push(
          listing.status == ListingStatus.published
              ? AppRoutes.sellerListingView(listing.id)
              : AppRoutes.sellerListing(listing.id),
        );
      case _ListingAction.edit:
        context.push(AppRoutes.sellerListing(listing.id));
      case _ListingAction.publish:
        await _run(
          listing,
          (r) => r.publish(listing.id),
          l10n.listingPublished,
        );
      case _ListingAction.unpublish:
        await _run(
          listing,
          (r) => r.unpublish(listing.id),
          l10n.listingUnpublished,
        );
      case _ListingAction.archive:
        if (await _confirmArchive() && mounted) {
          await _run(
            listing,
            (r) => r.archive(listing.id),
            l10n.listingArchived,
          );
        }
    }
  }

  Future<void> _run(
    SellerListing listing,
    Future<SellerListing> Function(SellerListingsRepository) action,
    String done,
  ) async {
    if (_busyId != null) return;
    setState(() => _busyId = listing.id);
    var message = done;
    try {
      await action(ref.read(sellerListingsRepositoryProvider));
    } on ListingFailure catch (failure) {
      if (!mounted) return;
      message = listingFailureMessage(AppLocalizations.of(context), failure);
    }
    if (!mounted) return;
    setState(() => _busyId = null);
    // Also after a failure: the listing may have changed meanwhile.
    ref.invalidate(sellerListingProvider(listing.id));
    ref.invalidate(sellerListingsProvider);
    ref.invalidate(sellerDashboardProvider);
    showAuthSnackBar(context, message, above: 70);
  }

  Future<bool> _confirmArchive() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.listingArchiveConfirmTitle),
        content: Text(l10n.listingArchiveConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: SellerColors.red),
            child: Text(l10n.listingArchive),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  // ---- the page

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listings = ref.watch(sellerListingsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _page,
        bottomNavigationBar: _AddButton(
          label: l10n.inventoryAdd,
          onPressed: () => startAddPart(context),
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                    child: widget.topBar.withBack(_back),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () =>
                          ref.refresh(sellerListingsProvider.future),
                      child: CustomScrollView(
                        controller: _scroll,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          const SliverToBoxAdapter(child: _Header()),
                          ...listings.when(
                            skipLoadingOnReload: true,
                            loading: () => const [
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            ],
                            error: (_, _) => [
                              _Message(
                                icon: Icons.cloud_off_rounded,
                                title: l10n.sellerListingsLoadFailed,
                                action: AiSmallButton(
                                  icon: Icons.refresh_rounded,
                                  label: l10n.sellerRetry,
                                  onPressed: () =>
                                      ref.invalidate(sellerListingsProvider),
                                ),
                              ),
                            ],
                            data: (all) => _list(l10n, all),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _list(AppLocalizations l10n, List<SellerListing> all) {
    if (all.isEmpty) {
      return [
        _Message(
          icon: Icons.inventory_2_outlined,
          title: l10n.sellerListingsEmpty,
          body: l10n.sellerListingsEmptyBody,
        ),
      ];
    }

    // As many as each tab shows, with the search and the filter.
    final matching = _shown(all, null);
    int count(ListingStatus status) =>
        matching.where((listing) => listing.status == status).length;
    final statuses = [
      ..._mainStatuses,
      for (final status in _otherStatuses)
        if (all.any((listing) => listing.status == status)) status,
    ];
    // Its chip may be gone since it was chosen.
    final status = statuses.contains(_status) ? _status : null;
    final shown = _shown(all, status);

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: _SearchBar(
            controller: _search,
            filtered: _filter.isActive,
            onChanged: () => setState(() {}),
            onFilter: () => _openFilter(all, status),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // The four of the design fill the row; more of them scroll.
            final width = (constraints.maxWidth - 2 * 9 - 3 * 6) / 4;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(9, 11, 9, 11),
              child: Row(
                spacing: 6,
                children: [
                  _StatusChip(
                    label: l10n.inventoryCount(
                      l10n.sellerListingsFilterAll,
                      matching.length,
                    ),
                    minWidth: width,
                    selected: status == null,
                    onTap: () => setState(() => _status = null),
                  ),
                  for (final option in statuses)
                    _StatusChip(
                      label: l10n.inventoryCount(
                        listingStatusLabel(l10n, option),
                        count(option),
                      ),
                      dot: _statusColors(option).dot,
                      minWidth: width,
                      selected: status == option,
                      onTap: () => setState(() => _status = option),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      if (_filter.isActive)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 0, 9, 9),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (_filter.sort != InventorySort.newest)
                  _ActiveChoice(
                    icon: Icons.swap_vert_rounded,
                    label: inventorySortLabel(l10n, _filter.sort),
                    onRemove: () => _setFilter(
                      InventoryFilter(condition: _filter.condition),
                    ),
                  ),
                if (_filter.condition case final condition?)
                  _ActiveChoice(
                    icon: Icons.tune_rounded,
                    label: l10n.priceCondition(
                      listingConditionLabel(l10n, condition),
                    ),
                    onRemove: () =>
                        _setFilter(InventoryFilter(sort: _filter.sort)),
                  ),
              ],
            ),
          ),
        ),
      if (shown.isEmpty)
        _Message(
          icon: Icons.search_off_rounded,
          title: l10n.inventoryNoMatch,
          action: AiSmallButton(
            icon: Icons.restart_alt_rounded,
            label: l10n.inventoryShowAll,
            onPressed: _showAll,
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          sliver: SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _ListingCard(
              key: ValueKey(shown[index].id),
              listing: shown[index],
              busy: _busyId == shown[index].id,
              onAction: (action) => _act(shown[index], action),
            ),
          ),
        ),
    ];
  }
}

/// The dot, the text and the background of a state.
({Color dot, Color text, Color background}) _statusColors(
  ListingStatus status,
) => switch (status) {
  ListingStatus.published => (
    dot: AiColors.check,
    text: AiColors.green,
    background: const Color(0xFFD9FBDD),
  ),
  ListingStatus.draft => (
    dot: const Color(0xFF85839B),
    text: const Color(0xFF1B1A3A),
    background: const Color(0xFFE9E8EE),
  ),
  ListingStatus.sold => (
    dot: const Color(0xFF0A6CFF),
    text: const Color(0xFF0059D6),
    background: const Color(0xFFD5F0FF),
  ),
  ListingStatus.reserved => (
    dot: SellerColors.amber,
    text: SellerColors.amber,
    background: SellerColors.amberSoft,
  ),
  ListingStatus.archived => (
    dot: AiColors.waiting,
    text: AiColors.waiting,
    background: AiColors.lavender,
  ),
};

/// The title over the shelf, which stands on the search bar.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        const PositionedDirectional(
          end: 0,
          bottom: 0,
          child: ExcludeSemantics(
            child: Image(image: AssetImage('$_assets/shelf.png'), width: 201),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 122, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: ExcludeSemantics(
                  child: Image(
                    image: AssetImage('$_assets/layers.png'),
                    width: 32,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.sellerListingsTitle,
                          style: aiHeadingStyle.copyWith(
                            fontSize: 22,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      l10n.sellerListingsSubtitle,
                      style: aiValueStyle.copyWith(
                        color: AiColors.text,
                        fontSize: 12,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const _shadow = [
  BoxShadow(color: Color(0x1F5A00FF), blurRadius: 7, offset: Offset(0, 1.5)),
];

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.filtered,
    required this.onChanged,
    required this.onFilter,
  });

  final TextEditingController controller;

  /// Some are hidden, or in another order: a dot on the filter button.
  final bool filtered;
  final VoidCallback onChanged;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: BorderSide(color: color, width: 1.2),
    );
    return Row(
      spacing: 9,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              boxShadow: _shadow,
            ),
            child: TextField(
              controller: controller,
              onChanged: (_) => onChanged(),
              textInputAction: TextInputAction.search,
              style: aiValueStyle,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                hintText: l10n.inventorySearch,
                hintMaxLines: 1,
                hintStyle: aiValueStyle.copyWith(
                  color: AiColors.text,
                  fontSize: 13,
                  overflow: TextOverflow.ellipsis,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AiColors.navy,
                  size: 22,
                ),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.inventoryClearSearch,
                        icon: const Icon(Icons.close_rounded, size: 20),
                        color: AiColors.navy,
                        onPressed: () {
                          controller.clear();
                          onChanged();
                        },
                      ),
                constraints: const BoxConstraints(minHeight: 44),
                border: border(const Color(0xFFD9D3F5)),
                enabledBorder: border(const Color(0xFFD9D3F5)),
                focusedBorder: border(AiColors.violet),
              ),
            ),
          ),
        ),
        Tooltip(
          message: l10n.inventoryFilter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              boxShadow: _shadow,
            ),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              child: InkWell(
                onTap: onFilter,
                borderRadius: BorderRadius.circular(11),
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: Badge(
                      isLabelVisible: filtered,
                      backgroundColor: AiColors.violet,
                      child: const Icon(
                        Icons.tune_rounded,
                        color: AiColors.violet,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A choice from the filter that is on; a tap turns it off.
class _ActiveChoice extends StatelessWidget {
  const _ActiveChoice({
    required this.icon,
    required this.label,
    required this.onRemove,
  });

  final IconData icon;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context).inventoryRemoveFilter,
    child: Material(
      color: Colors.white,
      shape: const StadiumBorder(side: BorderSide(color: AiColors.violet)),
      child: InkWell(
        onTap: onRemove,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Icon(icon, size: 16, color: AiColors.violet),
              Flexible(
                child: Text(
                  label,
                  style: aiValueStyle.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.close_rounded, size: 16, color: AiColors.violet),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.minWidth,
    required this.selected,
    required this.onTap,
    this.dot,
  });

  final String label;
  final double minWidth;
  final bool selected;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? const Color(0xFF4A00EE) : const Color(0xFFECE8FC),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth, minHeight: 34),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (dot case final dot?)
                  CircleAvatar(
                    radius: 3.8,
                    backgroundColor: selected ? Colors.white : dot,
                  ),
                Text(
                  label,
                  style: aiValueStyle.copyWith(
                    color: selected ? Colors.white : AiColors.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    super.key,
    required this.listing,
    required this.busy,
    required this.onAction,
  });

  final SellerListing listing;
  final bool busy;
  final ValueChanged<_ListingAction> onAction;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        boxShadow: _shadow,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () => context.push(AppRoutes.sellerListing(listing.id)),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // A small phone, or large text: the price goes below.
                final narrow =
                    constraints.maxWidth <
                    MediaQuery.textScalerOf(context).scale(325);
                final about = _about(context);
                final sale = _sale(context, narrow: narrow);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Its square is cut to this shape.
                    SizedBox(
                      width: 78,
                      height: 64,
                      child: ListingPicture(
                        photo: listing.cover,
                        size: 78,
                        radius: 8,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (narrow)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [about, sale],
                        ),
                      )
                    else ...[
                      Expanded(flex: 146, child: about),
                      const SizedBox(width: 6),
                      Expanded(flex: 88, child: sale),
                    ],
                    _menu(context),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Name, brand and part number.
  Widget _about(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = listing.brand?.trim() ?? '';
    final oem = listing.oemNumber?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          listing.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: aiHeadingStyle.copyWith(
            fontSize: 14,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (brand.isNotEmpty) ListingBrand(brand),
        if (oem.isNotEmpty)
          Text(
            l10n.inventoryOem(oem),
            style: aiValueStyle.copyWith(color: AiColors.text, fontSize: 12),
          ),
      ],
    );
  }

  /// State, price and what is left.
  Widget _sale(BuildContext context, {required bool narrow}) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final colors = _statusColors(listing.status);
    final cents = listing.priceCents;
    final missing = listing.missing.length;

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          CircleAvatar(radius: 3.6, backgroundColor: colors.dot),
          Flexible(
            child: Text(
              listingStatusLabel(l10n, listing.status),
              style: aiValueStyle.copyWith(
                color: colors.text,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    final price = cents == null
        ? Text(
            l10n.sellerListingsNoPrice,
            style: aiValueStyle.copyWith(color: AiColors.text, fontSize: 12.5),
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              // Whole euros without the cents.
              formatMoney(cents, lang, decimals: cents % 100 == 0 ? 0 : 2),
              style: aiHeadingStyle.copyWith(
                color: const Color(0xFF4A00EE),
                fontSize: 15.5,
                height: 1.2,
              ),
            ),
          );
    final below = switch (listing.status) {
      ListingStatus.draft =>
        missing == 0
            ? l10n.sellerListingsReady
            : l10n.sellerListingsToFinish(missing),
      // Nothing changes on it once it is sold.
      ListingStatus.sold => switch (listing.updatedAt) {
        final date? => l10n.inventorySoldOn(
          DateFormat.yMMMd(lang == 'fr' ? 'fr' : 'en_GB')
              .format(date.toLocal()),
        ),
        null => null,
      },
      ListingStatus.archived => null,
      _ => l10n.inventoryStock(listing.quantity),
    };
    final stock = below == null
        ? null
        : Text(
            below,
            style: aiValueStyle.copyWith(color: AiColors.text, fontSize: 12),
          );

    return narrow
        ? Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [pill, price, ?stock],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [pill, price, ?stock],
          );
  }

  Widget _menu(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (busy) {
      return const SizedBox.square(
        dimension: 32,
        child: Padding(
          padding: EdgeInsets.all(7),
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      );
    }

    PopupMenuItem<_ListingAction> item(
      _ListingAction action,
      IconData icon,
      String label, {
      Color color = AiColors.navy,
    }) => PopupMenuItem(
      value: action,
      child: Row(
        spacing: 12,
        children: [
          Icon(
            icon,
            size: 21,
            color: color == AiColors.navy ? AiColors.violet : color,
          ),
          Flexible(
            child: Text(
              label,
              style: aiValueStyle.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    final draft = listing.isDraft;
    final onSale = listing.status == ListingStatus.published;
    return SizedBox(
      width: 32,
      height: 32,
      child: PopupMenuButton<_ListingAction>(
        tooltip: l10n.inventoryActions,
        padding: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        icon: const Icon(
          Icons.more_horiz_rounded,
          color: AiColors.navy,
          size: 24,
        ),
        onSelected: onAction,
        itemBuilder: (_) => [
          if (!draft)
            item(
              _ListingAction.view,
              Icons.visibility_outlined,
              l10n.publishedView,
            ),
          if (draft || onSale)
            item(_ListingAction.edit, Icons.edit_outlined, l10n.previewEdit),
          if (draft && listing.missing.isEmpty)
            item(
              _ListingAction.publish,
              Icons.storefront_rounded,
              l10n.listingPublish,
            ),
          if (onSale)
            item(
              _ListingAction.unpublish,
              Icons.visibility_off_outlined,
              l10n.listingUnpublish,
            ),
          if (draft || onSale)
            item(
              _ListingAction.archive,
              Icons.inventory_2_outlined,
              l10n.listingArchive,
              color: SellerColors.red,
            ),
        ],
      ),
    );
  }
}

/// Always in reach, below the list.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 6, 9, 10),
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF4A00EE),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 13,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                  Text(
                    label,
                    style: aiHeadingStyle.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Empty, nothing found, or failed to load.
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
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
      child: Column(
        spacing: 12,
        children: [
          Icon(icon, size: 54, color: AiColors.violet),
          Text(
            title,
            textAlign: TextAlign.center,
            style: aiHeadingStyle.copyWith(fontSize: 18),
          ),
          if (body case final body?)
            Text(
              body,
              textAlign: TextAlign.center,
              style: aiValueStyle.copyWith(color: AiColors.text, height: 1.35),
            ),
          ?action,
        ],
      ),
    ),
  );
}
