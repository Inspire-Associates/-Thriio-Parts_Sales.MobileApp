import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../marketplace/home/presentation/widgets/home_header.dart';
import '../../../../marketplace/parts/application/known_parts_controller.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/part_actions.dart';
import '../../../saved_parts/application/saved_parts_controller.dart';
import '../../../vehicle_selection/application/my_vehicles_controller.dart';
import '../../../vehicle_selection/data/vehicle_data.dart';
import '../../application/part_search_providers.dart';
import '../../data/part_search.dart';
import '../../data/part_search_repository.dart';
import '../widgets/result_part_card.dart';
import '../widgets/results_filter_drawer.dart';

const String _heroImage = 'assets/images/search_results/results_hero.png';

/// The parts found for [query], a page at a time, with the buyer's vehicle
/// (only parts that fit it, unless they ask for all), a filter panel and
/// the order. Counts and filter choices come from the server.
class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key, required this.query});

  final PartSearchQuery query;

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  static const double _maxContentWidth = 900;

  final GlobalKey<ScaffoldState> _scaffold = GlobalKey();
  final ScrollController _scroll = ScrollController();

  SearchFilters _filters = const SearchFilters();
  SearchSort _sort = SearchSort.relevance;
  int _page = 1;

  /// Picked with "Change" on this screen: wins over the text's vehicle.
  String? _vehicle;

  PartSearchPage? _result;
  bool _loading = false;
  Object? _error;
  int _request = 0;

  /// A new panel (and draft) each time it opens.
  int _drawer = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  PartSearchRequest _requestFor({
    SearchFilters? filters,
    int? page,
    int? pageSize,
  }) => PartSearchRequest(
    widget.query.text,
    page: page ?? _page,
    pageSize: pageSize ?? HttpPartSearchRepository.pageSize,
    filters: filters ?? _filters,
    sort: _sort,
    vehicle: _vehicle,
    myVehicle: ref.read(myVehiclesProvider).selected?.name,
  );

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(partSearchRepositoryProvider)
          .search(_requestFor());
      if (!mounted || request != _request) return;
      ref.read(knownPartsProvider.notifier).remember(page.items);
      setState(() {
        _result = page;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _goTo(int page) {
    setState(() => _page = page);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _load();
  }

  void _setFilters(SearchFilters filters) {
    setState(() {
      _filters = filters;
      _page = 1;
    });
    _load();
  }

  void _setSort(SearchSort sort) {
    setState(() {
      _sort = sort;
      _page = 1;
    });
    _load();
  }

  void _openFilters() {
    setState(() => _drawer++);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scaffold.currentState?.openEndDrawer(),
    );
  }

  void _changeVehicle() => context.push(AppRoutes.vehicleSelection);

  void _back() => Navigator.of(context).maybePop();

  /// Price, conditions, part type, and "only parts that fit".
  int _activeFilters(PartSearchPage? page) =>
      (_filters.hasPrice ? 1 : 0) +
      (_filters.conditions.isNotEmpty ? 1 : 0) +
      (_filters.categorySlug != null ||
              (!_filters.allCategories && page?.understood.category != null)
          ? 1
          : 0) +
      (_filters.brand != null ? 1 : 0) +
      (page?.vehicleApplied == true ? 1 : 0);

  /// The buyer's own vehicle when the names match, for its details and
  /// picture; else a catalogue sample for the picture only.
  FilterVehicle? _vehicleView(String? name) {
    if (name == null) return null;
    final mine = ref.read(myVehiclesProvider);
    final own = [
      ?mine.selected,
      ...mine.saved,
    ].where((vehicle) => vehicle.name == name).firstOrNull;
    final picture =
        own?.image ??
        VehicleCatalog.samples
            .where((vehicle) => vehicle.name == name)
            .firstOrNull
            ?.image;
    return FilterVehicle(
      name: name,
      // A year read in the text, for a vehicle that is not the buyer's.
      details:
          own?.details ??
          switch (_result?.understood.year) {
            final year? => '$year',
            null => null,
          },
      image: picture == null ? null : VehicleCatalog.asset(picture),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = _result;
    final saved = ref.watch(savedPartsProvider).toSet();
    final canBuy = ref.watch(cartAvailableProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    // "Change": a vehicle picked in the selector replaces this search's.
    ref.listen(myVehiclesProvider.select((mine) => mine.selected?.name), (
      previous,
      next,
    ) {
      if (next != null && next != previous) {
        setState(() {
          _vehicle = next;
          _page = 1;
        });
        _load();
      }
    });

    final vehicle = _vehicleView(page?.vehicle);
    final filterCount = _activeFilters(page);

    final List<Widget> list;
    if (page == null && _error != null) {
      list = [
        _Message(
          icon: Icons.wifi_off_rounded,
          title: l10n.searchErrorTitle,
          body: l10n.searchErrorBody,
          action: FilledButton(onPressed: _load, child: Text(l10n.searchRetry)),
        ),
      ];
    } else if (page == null) {
      list = const [
        Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    } else {
      list = [
        _VehicleStrip(
          vehicle: vehicle,
          applied: page.vehicleApplied,
          onChange: _changeVehicle,
        ),
        if (page.relaxed) ...[
          const SizedBox(height: 10),
          _Note(text: l10n.searchRelaxed),
        ],
        const SizedBox(height: 14),
        _Toolbar(
          total: page.total,
          filterCount: filterCount,
          sort: _sort,
          onFilter: _openFilters,
          onSort: _setSort,
        ),
        const SizedBox(height: 12),
        if (_error != null)
          _Note(
            text: l10n.searchErrorBody,
            action: TextButton(onPressed: _load, child: Text(l10n.searchRetry)),
          ),
        if (page.items.isEmpty)
          _empty(l10n, page, filterCount)
        else ...[
          for (final part in page.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ResultPartCard(
                part: part,
                saved: saved.contains(part.id),
                fits: page.vehicle == null
                    ? null
                    : page.fittingIds.contains(part.id),
                onOpen: () => context.push(AppRoutes.partDetailsFor(part.id)),
                onToggleSaved: () => toggleSavedPart(context, ref, part),
                onAddToCart: canBuy
                    ? () => addPartToCart(context, ref, part)
                    : null,
              ),
            ),
          if (page.pageCount > 1) ...[
            const SizedBox(height: 4),
            _Pager(page: page.page, pageCount: page.pageCount, onPage: _goTo),
          ],
        ],
      ];
    }

    return Scaffold(
      key: _scaffold,
      backgroundColor: AppColors.background,
      endDrawerEnableOpenDragGesture: false,
      endDrawer: page == null
          ? null
          : ResultsFilterDrawer(
              key: ValueKey(_drawer),
              initial: _filters,
              facets: page.facets,
              total: page.total,
              detectedCategory: page.understood.category,
              vehicle: vehicle,
              onAddVehicle: () {
                Navigator.of(context).pop();
                _changeVehicle();
              },
              count: (draft) => ref
                  .read(partSearchRepositoryProvider)
                  .search(_requestFor(filters: draft, page: 1, pageSize: 1)),
              onApply: _setFilters,
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      HeaderIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: _back,
                      ),
                      const Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AppLogo(width: 120),
                          ),
                        ),
                      ),
                      HeaderIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: l10n.notifications,
                        onPressed: () => context.push(AppRoutes.notifications),
                      ),
                      if (canBuy) ...[
                        const SizedBox(width: 8),
                        HeaderIconButton(
                          icon: Icons.shopping_cart_outlined,
                          tooltip: cartCount == 0
                              ? l10n.cart
                              : l10n.cartWithCount(cartCount),
                          onPressed: () => context.push(AppRoutes.cart),
                          badge: cartCount > 0
                              ? HeaderCountBadge(cartCount)
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                // Keeps the results on screen while the next ones load.
                SizedBox(
                  height: 2,
                  child: _loading && page != null
                      ? const LinearProgressIndicator(minHeight: 2)
                      : null,
                ),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      _Hero(
                        query: widget.query.text,
                        total: page?.total,
                        onEdit: _back,
                      ),
                      const SizedBox(height: 14),
                      ...list,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(AppLocalizations l10n, PartSearchPage page, int filterCount) {
    final filtered =
        _filters.hasPrice ||
        _filters.conditions.isNotEmpty ||
        _filters.categorySlug != null ||
        _filters.brand != null;
    if (filtered) {
      return _Message(
        icon: Icons.filter_alt_off_outlined,
        title: l10n.searchNoResultsTitle,
        body: l10n.resultsNoneFiltered,
        action: OutlinedButton(
          onPressed: () =>
              _setFilters(SearchFilters(allVehicles: _filters.allVehicles)),
          child: Text(l10n.resultsClearFilters),
        ),
      );
    }
    if (page.vehicle case final vehicle? when page.vehicleApplied) {
      return _Message(
        icon: Icons.search_off_rounded,
        title: l10n.searchNoResultsTitle,
        body: l10n.searchNoResultsVehicle(vehicle),
        action: OutlinedButton(
          onPressed: () => _setFilters(_filters.copyWith(allVehicles: true)),
          child: Text(l10n.resultsShowAllParts),
        ),
      );
    }
    return _Message(
      icon: Icons.search_off_rounded,
      title: l10n.searchNoResultsTitle,
      body: page.understood.oemNumber != null
          ? l10n.searchOemHelp
          : l10n.searchNoResultsBody,
      action: OutlinedButton(
        onPressed: _back,
        child: Text(l10n.searchEditQuery),
      ),
    );
  }
}

/// Teal magnifier, "Search Results", the count and the search text (a tap
/// goes back to change it), and the parts picture on the right.
class _Hero extends StatelessWidget {
  const _Hero({required this.query, required this.total, required this.onEdit});

  final String query;
  final int? total;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final pictureWidth = (constraints.maxWidth * 0.36).clamp(0.0, 240.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.search_rounded,
                color: AppColors.accent,
                size: 40,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.resultsTitle,
                        maxLines: 1,
                        style: AppTypography.pageHeading.copyWith(
                          fontSize: 24,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    liveRegion: true,
                    hint: l10n.searchEditQuery,
                    child: InkWell(
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(6),
                      child: Text(
                        total == null
                            ? '“$query”'
                            : l10n.resultsMatching(total!, query),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.supporting.copyWith(
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            ExcludeSemantics(
              child: Image.asset(
                _heroImage,
                width: pictureWidth,
                fit: BoxFit.contain,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The vehicle the results are for, with "Change"; or a prompt to add one.
class _VehicleStrip extends StatelessWidget {
  const _VehicleStrip({
    required this.vehicle,
    required this.applied,
    required this.onChange,
  });

  final FilterVehicle? vehicle;
  final bool applied;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vehicle = this.vehicle;
    final title = AppTypography.cardHeading.copyWith(
      fontSize: 16.5,
      fontWeight: FontWeight.w800,
    );
    final button = FilledButton(
      onPressed: onChange,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.secondary,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: AppTypography.button.copyWith(fontSize: 14),
      ),
      child: Text(
        vehicle == null ? l10n.resultsAddVehicle : l10n.resultsChangeVehicle,
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: resultsCardDecoration(color: AppColors.surface),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Small phone or large text: the button goes under the name.
          final narrow =
              constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
              300;
          final details = vehicle == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.resultsNoVehicleTitle, style: title),
                    const SizedBox(height: 2),
                    Text(
                      l10n.resultsNoVehicleBody,
                      style: AppTypography.supporting.copyWith(fontSize: 12.5),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.name, style: title),
                    if (vehicle.details case final details?)
                      Text(
                        details,
                        style: AppTypography.supporting.copyWith(
                          fontSize: 12.5,
                        ),
                      ),
                    const SizedBox(height: 5),
                    ResultPill(
                      label: applied
                          ? l10n.resultsVehicleMatched
                          : l10n.resultsVehicleAllParts,
                      icon: applied
                          ? Icons.check_circle_rounded
                          : Icons.all_inclusive_rounded,
                      background: applied ? AppColors.mint : AppColors.lavender,
                      color: applied
                          ? AppColors.darkTeal
                          : AppColors.darkPurple,
                    ),
                  ],
                );
          return Row(
            children: [
              VehiclePicture(
                image: vehicle?.image,
                width: narrow ? 64 : 80,
                height: narrow ? 40 : 48,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [details, const SizedBox(height: 8), button],
                      )
                    : details,
              ),
              if (!narrow) ...[const SizedBox(width: 8), button],
            ],
          );
        },
      ),
    );
  }
}

/// Filter (with how many are on), the count, and the order.
class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.total,
    required this.filterCount,
    required this.sort,
    required this.onFilter,
    required this.onSort,
  });

  final int total;
  final int filterCount;
  final SearchSort sort;
  final VoidCallback onFilter;
  final ValueChanged<SearchSort> onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String label(SearchSort sort) => switch (sort) {
      SearchSort.relevance => l10n.resultsSortRelevance,
      SearchSort.newest => l10n.resultsSortNewest,
      SearchSort.priceLowHigh => l10n.resultsSortPriceLow,
      SearchSort.priceHighLow => l10n.resultsSortPriceHigh,
    };
    final pill = BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

    final filter = Semantics(
      button: true,
      label: filterCount == 0
          ? l10n.resultsFilter
          : l10n.resultsFilterActive(filterCount),
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: Ink(
              decoration: pill,
              child: InkWell(
                onTap: onFilter,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        color: AppColors.primary,
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.resultsFilter,
                        style: AppTypography.button.copyWith(
                          color: AppColors.primary,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (filterCount > 0)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                width: 21,
                height: 21,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$filterCount',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final count = Text(
      l10n.resultsCount(total),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.supporting.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
    final sorter = PopupMenuButton<SearchSort>(
      tooltip: l10n.resultsSortBy,
      initialValue: sort,
      onSelected: onSort,
      itemBuilder: (_) => [
        for (final option in SearchSort.values)
          PopupMenuItem(value: option, child: Text(label(option))),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
        decoration: pill,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: '${l10n.resultsSortBy}: ',
                  children: [
                    TextSpan(
                      text: label(sort),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(
                  fontSize: 13.5,
                  color: AppColors.primary,
                ),
              ),
            ),
            const Icon(Icons.expand_more_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
            330;
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  filter,
                  const SizedBox(width: 12),
                  Expanded(child: count),
                ],
              ),
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight, child: sorter),
            ],
          );
        }
        return Row(
          children: [
            filter,
            const SizedBox(width: 12),
            Expanded(child: count),
            const SizedBox(width: 8),
            Flexible(
              flex: 2,
              child: Align(alignment: Alignment.centerRight, child: sorter),
            ),
          ],
        );
      },
    );
  }
}

/// "‹ Previous  1 2 3  Next ›", at most five numbers around the current.
class _Pager extends StatelessWidget {
  const _Pager({
    required this.page,
    required this.pageCount,
    required this.onPage,
  });

  final int page;
  final int pageCount;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final first = (page - 2).clamp(1, (pageCount - 4).clamp(1, pageCount));
    final last = (first + 4).clamp(1, pageCount);
    final side = OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border),
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: page > 1 ? () => onPage(page - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
          label: Text(l10n.resultsPrevious),
          style: side,
        ),
        for (var number = first; number <= last; number++)
          Semantics(
            selected: number == page,
            label: l10n.resultsPage(number),
            excludeSemantics: true,
            button: true,
            child: SizedBox.square(
              dimension: 42,
              child: number == page
                  ? FilledButton(
                      onPressed: null,
                      style: FilledButton.styleFrom(
                        disabledBackgroundColor: AppColors.accent,
                        disabledForegroundColor: AppColors.white,
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: Text('$number'),
                    )
                  : OutlinedButton(
                      onPressed: () => onPage(number),
                      style: side.copyWith(
                        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                        shape: const WidgetStatePropertyAll(CircleBorder()),
                      ),
                      child: Text('$number'),
                    ),
            ),
          ),
        Directionality(
          // Arrow after the word.
          textDirection: TextDirection.rtl,
          child: OutlinedButton.icon(
            onPressed: page < pageCount ? () => onPage(page + 1) : null,
            icon: const Icon(Icons.chevron_left_rounded),
            label: Text(l10n.resultsNext),
            style: side,
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.darkPurple,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.supporting.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Empty or failed: an icon, a title, a line and one action.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: Column(
        children: [
          Icon(icon, size: 56, color: AppColors.secondary),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.sectionHeading.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTypography.supporting.copyWith(height: 1.4),
          ),
          const SizedBox(height: 18),
          action,
        ],
      ),
    );
  }
}
