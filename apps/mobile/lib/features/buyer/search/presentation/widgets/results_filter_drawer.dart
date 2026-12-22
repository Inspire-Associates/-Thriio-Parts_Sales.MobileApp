import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/models/part_summary.dart';
import '../../../../../shared/utilities/price_formatter.dart';
import '../../data/part_search_repository.dart';

/// The vehicle shown in the panel's Compatibility section.
class FilterVehicle {
  const FilterVehicle({required this.name, this.details, this.image});

  final String name;

  /// "2018 • 1.8L • GLi", when it is one of the buyer's vehicles.
  final String? details;

  /// Asset path, or null for the car icon.
  final String? image;
}

/// The filter panel: price, condition, compatibility and part type, each
/// with how many results it would give. Works on a draft: closing it drops
/// the changes, Apply keeps them. The Apply button counts the results of
/// the draft as the buyer changes it.
class ResultsFilterDrawer extends StatefulWidget {
  const ResultsFilterDrawer({
    super.key,
    required this.initial,
    required this.facets,
    required this.total,
    required this.count,
    required this.onApply,
    this.detectedCategory,
    this.vehicle,
    this.onAddVehicle,
  });

  /// Waits this long after the last change before counting.
  static const Duration countDelay = Duration(milliseconds: 300);

  final SearchFilters initial;

  /// From the results on screen; refreshed as the draft changes.
  final SearchFacets facets;

  /// Results of [initial].
  final int total;

  /// The results of a draft (one item is enough: total and facets).
  final Future<PartSearchPage> Function(SearchFilters draft) count;
  final ValueChanged<SearchFilters> onApply;

  /// The part type named in the search text: chosen until the buyer
  /// picks another, or all.
  final String? detectedCategory;
  final FilterVehicle? vehicle;
  final VoidCallback? onAddVehicle;

  @override
  State<ResultsFilterDrawer> createState() => _ResultsFilterDrawerState();
}

class _ResultsFilterDrawerState extends State<ResultsFilterDrawer> {
  late SearchFilters _draft = widget.initial;
  late SearchFacets _facets = widget.facets;
  late int? _total = widget.total;

  /// The slider's ends, in whole euros, from the first facets.
  late final (int, int)? _bounds = _priceBounds(widget.facets);

  Timer? _timer;
  int _request = 0;

  static (int, int)? _priceBounds(SearchFacets facets) {
    final min = facets.minPriceCents;
    final max = facets.maxPriceCents;
    if (min == null || max == null) return null;
    final low = (min / 100).floor() ~/ 10 * 10;
    final high = ((max / 100).ceil() + 9) ~/ 10 * 10;
    return high > low ? (low, high) : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _change(SearchFilters draft) {
    setState(() {
      _draft = draft;
      _total = null;
    });
    _timer?.cancel();
    _timer = Timer(ResultsFilterDrawer.countDelay, () => _count(draft));
  }

  Future<void> _count(SearchFilters draft) async {
    final request = ++_request;
    try {
      final page = await widget.count(draft);
      if (!mounted || request != _request) return;
      setState(() {
        _total = page.total;
        _facets = page.facets;
      });
    } catch (_) {
      // Counting is a help: Apply still works without it.
      if (mounted && request == _request) setState(() => _total = null);
    }
  }

  /// The part type in effect: the one chosen, else the one in the text.
  String? get _partTypeSlug =>
      _draft.categorySlug ??
      (_draft.allCategories ? null : widget.detectedCategory);

  // Every part type too: else the one named in the text comes back.
  void _clear() =>
      _change(SearchFilters(allCategories: widget.detectedCategory != null));

  void _apply() {
    widget.onApply(_draft);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final language = Localizations.localeOf(context).languageCode;

    return Drawer(
      // A strip of the results stays visible on a phone, to tap away.
      width: width < 600
          ? width * 0.9
          : (width * 0.7).clamp(420.0, 620.0).toDouble(),
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.tune_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.filterTitle,
                            style: AppTypography.pageHeading.copyWith(
                              fontSize: 22,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.filterSubtitle,
                          style: AppTypography.supporting.copyWith(
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.lavender,
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                children: [
                  // Hidden when no result has a price range to choose in.
                  if (_bounds case final bounds?)
                    _Section(
                      title: l10n.filterPrice,
                      icon: Icons.sell_outlined,
                      children: [_price(l10n, language, bounds)],
                    ),
                  _Section(
                    title: l10n.filterCondition,
                    icon: Icons.layers_outlined,
                    children: [_conditions(l10n)],
                  ),
                  _Section(
                    title: l10n.filterCompatibility,
                    icon: Icons.directions_car_outlined,
                    children: _compatibility(l10n),
                  ),
                  _Section(
                    title: l10n.filterOther,
                    icon: Icons.tune_rounded,
                    last: true,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final side =
                              constraints.maxWidth /
                                  MediaQuery.textScalerOf(context).scale(1) >=
                              300;
                          final type = _partType(l10n, language);
                          final brand = _brand(l10n);
                          return side
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: type),
                                    const SizedBox(width: 10),
                                    Expanded(child: brand),
                                  ],
                                )
                              : Column(
                                  children: [
                                    type,
                                    const SizedBox(height: 12),
                                    brand,
                                  ],
                                );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: _clear,
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.filterClearAll),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: AppTypography.button.copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: FilledButton.icon(
                      onPressed: _total == 0 ? null : _apply,
                      icon: const Icon(Icons.filter_alt_outlined),
                      label: _total == null
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(l10n.filterApply(_total!)),
                            ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.darkTeal,
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: AppTypography.button.copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _price(AppLocalizations l10n, String language, (int, int) bounds) {
    String euros(int value) => PriceFormatter.format(
      priceInCents: value * 100,
      languageCode: language,
    );
    final (low, high) = bounds;
    final start = ((_draft.minPriceCents ?? low * 100) / 100)
        .clamp(low, high)
        .toDouble();
    final end = ((_draft.maxPriceCents ?? high * 100) / 100)
        .clamp(start, high)
        .toDouble();

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.secondary,
            inactiveTrackColor: AppColors.lavender,
            thumbColor: AppColors.surface,
            overlayColor: AppColors.secondary.withValues(alpha: 0.12),
            trackHeight: 5,
            rangeThumbShape: const _RingThumb(),
          ),
          child: RangeSlider(
            values: RangeValues(start, end),
            min: low.toDouble(),
            max: high.toDouble(),
            divisions: ((high - low) ~/ 5).clamp(1, 400),
            labels: RangeLabels(euros(start.round()), euros(end.round())),
            semanticFormatterCallback: (value) => euros(value.round()),
            onChanged: (values) => _change(
              _draft.copyWith(
                minPriceCents: () => values.start.round() <= low
                    ? null
                    : values.start.round() * 100,
                maxPriceCents: () => values.end.round() >= high
                    ? null
                    : values.end.round() * 100,
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _PriceBox(
                label: l10n.filterMinimum,
                value: euros(start.round()),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text('–', style: TextStyle(color: AppColors.primary)),
            ),
            Expanded(
              child: _PriceBox(
                label: l10n.filterMaximum,
                value: euros(end.round()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _conditions(AppLocalizations l10n) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final condition in PartCondition.values)
            _CheckChip(
              label:
                  '${switch (condition) {
                    PartCondition.brandNew => l10n.partConditionNew,
                    PartCondition.used => l10n.partConditionUsed,
                    PartCondition.refurbished => l10n.partConditionRefurbished,
                  }} (${_facets.conditions[condition] ?? 0})',
              selected: _draft.conditions.contains(condition),
              onChanged: (selected) => _change(
                _draft.copyWith(
                  conditions: selected
                      ? {..._draft.conditions, condition}
                      : ({..._draft.conditions}..remove(condition)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _compatibility(AppLocalizations l10n) {
    final vehicle = widget.vehicle;
    if (vehicle == null) {
      return [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.filterNoVehicle,
                style: AppTypography.supporting.copyWith(height: 1.35),
              ),
            ),
            if (widget.onAddVehicle != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: widget.onAddVehicle,
                child: Text(l10n.resultsAddVehicle),
              ),
            ],
          ],
        ),
      ];
    }
    return [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            VehiclePicture(image: vehicle.image, width: 76, height: 46),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.name,
                    style: AppTypography.cardHeading.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (vehicle.details case final details?)
                    Text(
                      details,
                      style: AppTypography.supporting.copyWith(fontSize: 12.5),
                    ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkTeal,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            l10n.filterSelected,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      _Choice(
        label: l10n.filterOnlyFitting(_facets.fitting ?? 0),
        selected: !_draft.allVehicles,
        onTap: () => _change(_draft.copyWith(allVehicles: false)),
      ),
      _Choice(
        label: l10n.filterAllParts(_facets.allVehicles ?? 0),
        selected: _draft.allVehicles,
        onTap: () => _change(_draft.copyWith(allVehicles: true)),
      ),
    ];
  }

  Widget _partType(AppLocalizations l10n, String language) => _choiceDropdown(
    label: l10n.filterPartType,
    allLabel: l10n.filterAllTypes,
    selected: _partTypeSlug,
    choices: [
      for (final category in _facets.categories)
        (category.slug, category.name(language), category.count),
    ],
    onChanged: (value) => _change(
      _draft.copyWith(
        categorySlug: () => value,
        allCategories: value == null && widget.detectedCategory != null,
      ),
    ),
  );

  Widget _brand(AppLocalizations l10n) => _choiceDropdown(
    label: l10n.filterBrand,
    allLabel: l10n.filterAllBrands,
    selected: _draft.brand,
    choices: [
      for (final brand in _facets.brands) (brand.name, brand.name, brand.count),
    ],
    onChanged: (value) => _change(_draft.copyWith(brand: () => value)),
  );
}

/// A box of the panel, as in the design: "Part Type" small above the
/// choice in bold, and a chevron. The menu lists "All …" first, then each
/// choice with its count; a choice made before stays listed, though none
/// is left.
Widget _choiceDropdown({
  required String label,
  required String allLabel,
  required String? selected,
  required List<(String value, String text, int count)> choices,
  required ValueChanged<String?> onChanged,
}) {
  final items = [
    ('', allLabel, null),
    for (final (value, text, count) in choices) (value, text, count),
    if (selected != null && !choices.any((c) => c.$1 == selected))
      (selected, selected, null),
  ];
  final valueStyle = AppTypography.body.copyWith(
    color: AppColors.primary,
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w700,
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.border),
  );
  return DropdownButtonFormField<String>(
    // A new key when the choices change, so the shown value follows.
    key: ValueKey('$label|${selected ?? ''}|${choices.length}'),
    initialValue: selected ?? '',
    isExpanded: true,
    icon: const Icon(
      Icons.keyboard_arrow_down_rounded,
      color: AppColors.primary,
    ),
    borderRadius: BorderRadius.circular(14),
    style: valueStyle,
    // Room for the two lines of the box.
    isDense: false,
    itemHeight: null,
    decoration: InputDecoration(
      // Shown inside the box (below); kept here for screen readers.
      semanticCounterText: label,
      contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      filled: true,
      fillColor: AppColors.surface,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.secondary, width: 1.5),
      ),
    ),
    // "Part Type" small above the name; the menu adds the counts.
    selectedItemBuilder: (context) => [
      for (final (_, text, _) in items)
        Semantics(
          label: '$label: $text',
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.supporting.copyWith(fontSize: 12),
              ),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle,
              ),
            ],
          ),
        ),
    ],
    items: [
      for (final (value, text, count) in items)
        DropdownMenuItem(
          value: value,
          child: Text(
            count == null ? text : '$text ($count)',
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body.copyWith(
              fontSize: 14.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
    ],
    onChanged: (value) =>
        onChanged(value == null || value.isEmpty ? null : value),
  );
}

/// A collapsible block with an icon and a bold title; open at first.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
    this.last = false,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Theme(
          // No lines above and below an open tile.
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            iconColor: AppColors.primary,
            collapsedIconColor: AppColors.primary,
            leading: Icon(icon, color: AppColors.primary, size: 26),
            title: Text(
              title,
              style: AppTypography.sectionHeading.copyWith(fontSize: 17.5),
            ),
            children: children,
          ),
        ),
        if (!last) const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}

class _PriceBox extends StatelessWidget {
  const _PriceBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.supporting.copyWith(fontSize: 11)),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "☑ New (412)": a box that can be ticked, with any of the others.
class _CheckChip extends StatelessWidget {
  const _CheckChip({
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.lavender : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.secondary : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: () => onChanged(!selected),
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: selected
                      ? AppColors.secondary
                      : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.body.copyWith(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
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

/// One of two exclusive choices, a radio button as in the design.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.secondary : AppColors.textSecondary,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body.copyWith(
                    fontSize: 14.5,
                    color: AppColors.textPrimary,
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

/// White thumb with a purple ring, as in the design.
class _RingThumb extends RangeSliderThumbShape {
  const _RingThumb();

  static const double _radius = 11;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    TextDirection? textDirection,
    required SliderThemeData sliderTheme,
    Thumb? thumb,
    bool? isPressed,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center, _radius, Paint()..color = AppColors.surface);
    canvas.drawCircle(
      center,
      _radius - 1.5,
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
}

/// A vehicle's picture, or the car icon.
class VehiclePicture extends StatelessWidget {
  const VehiclePicture({
    super.key,
    required this.image,
    required this.width,
    required this.height,
  });

  final String? image;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    return SizedBox(
      width: width,
      height: height,
      child: image == null
          ? const Icon(
              Icons.directions_car_filled_rounded,
              color: AppColors.secondary,
              size: 36,
            )
          : Image.asset(
              image,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.directions_car_filled_rounded,
                color: AppColors.secondary,
                size: 36,
              ),
            ),
    );
  }
}
