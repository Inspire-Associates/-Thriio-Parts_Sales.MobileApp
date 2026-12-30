import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../ai_scan/presentation/widgets/ai_analysis_art.dart';
import '../../../ai_scan/presentation/widgets/ai_results_widgets.dart';
import '../../domain/seller_listing.dart';
import 'listing_widgets.dart';

enum InventorySort { newest, priceLow, priceHigh, stockLow }

String inventorySortLabel(AppLocalizations l10n, InventorySort sort) =>
    switch (sort) {
      InventorySort.newest => l10n.inventorySortNewest,
      InventorySort.priceLow => l10n.inventorySortPriceLow,
      InventorySort.priceHigh => l10n.inventorySortPriceHigh,
      InventorySort.stockLow => l10n.inventorySortStock,
    };

/// The order of the seller's parts, and which condition to show.
class InventoryFilter {
  const InventoryFilter({this.sort = InventorySort.newest, this.condition});

  final InventorySort sort;

  /// Null shows them all.
  final ListingCondition? condition;

  bool get isActive => sort != InventorySort.newest || condition != null;

  /// What can still be sold comes first by stock: a sold part has none left,
  /// which says nothing about what to restock.
  static int _stockGroup(SellerListing listing) => switch (listing.status) {
    ListingStatus.published || ListingStatus.reserved => 0,
    ListingStatus.draft => 1,
    ListingStatus.sold || ListingStatus.archived => 2,
  };

  /// [listings] come newest first.
  List<SellerListing> apply(List<SellerListing> listings) {
    final kept = [
      for (final listing in listings)
        if (condition == null || listing.condition == condition) listing,
    ];
    int compare(SellerListing a, SellerListing b) {
      final (priceA, priceB) = (a.priceCents, b.priceCents);
      return switch (sort) {
        InventorySort.newest => 0,
        InventorySort.stockLow => switch (_stockGroup(a) - _stockGroup(b)) {
          0 => a.quantity.compareTo(b.quantity),
          final group => group,
        },
        // Without a price: last, either way.
        _ when priceA == null || priceB == null =>
          (priceA == null ? 1 : 0) - (priceB == null ? 1 : 0),
        InventorySort.priceLow => priceA.compareTo(priceB),
        InventorySort.priceHigh => priceB.compareTo(priceA),
      };
    }

    // Equal ones stay newest first; List.sort alone doesn't promise that.
    final order = [for (final (index, _) in kept.indexed) index]
      ..sort((a, b) {
        final result = compare(kept[a], kept[b]);
        return result == 0 ? a.compareTo(b) : result;
      });
    return [for (final index in order) kept[index]];
  }
}

/// The order and the condition. Every tap goes to [onChanged] at once, so the
/// choice stays however the sheet is closed. [countOf] is how many parts a
/// filter would show.
Future<void> showInventoryFilter(
  BuildContext context, {
  required InventoryFilter current,
  required ValueChanged<InventoryFilter> onChanged,
  required int Function(InventoryFilter) countOf,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  builder: (_) =>
      _FilterSheet(current: current, onChanged: onChanged, countOf: countOf),
);

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.current,
    required this.onChanged,
    required this.countOf,
  });

  final InventoryFilter current;
  final ValueChanged<InventoryFilter> onChanged;
  final int Function(InventoryFilter) countOf;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late var _filter = widget.current;

  void _set(InventoryFilter filter) {
    setState(() => _filter = filter);
    widget.onChanged(filter);
  }

  Widget _choice(String label, bool selected, InventoryFilter filter) =>
      ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => _set(filter),
        showCheckmark: false,
        selectedColor: const Color(0xFF4A00EE),
        backgroundColor: AiColors.lavender,
        side: BorderSide.none,
        labelStyle: aiValueStyle.copyWith(
          color: selected ? Colors.white : AiColors.navy,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget section(String title, List<Widget> choices) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(title, style: aiHeadingStyle.copyWith(fontSize: 16)),
        Wrap(spacing: 8, runSpacing: 4, children: choices),
      ],
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            section(l10n.inventorySort, [
              for (final sort in InventorySort.values)
                _choice(
                  inventorySortLabel(l10n, sort),
                  _filter.sort == sort,
                  InventoryFilter(sort: sort, condition: _filter.condition),
                ),
            ]),
            section(l10n.listingConditionLabel, [
              for (final condition in [null, ...ListingCondition.values])
                _choice(
                  condition == null
                      ? l10n.inventoryAnyCondition
                      : listingConditionLabel(l10n, condition),
                  _filter.condition == condition,
                  InventoryFilter(sort: _filter.sort, condition: condition),
                ),
            ]),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4A00EE),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(
                l10n.inventoryCount(
                  l10n.inventoryApply,
                  widget.countOf(_filter),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
