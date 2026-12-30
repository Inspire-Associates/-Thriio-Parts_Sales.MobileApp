import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../domain/listing_catalogue.dart';
import '../../domain/seller_listing.dart';
import '../providers/seller_listings_providers.dart';

/// Accents and case ignored: "electricite" finds "Électricité".
String foldListingText(String text) {
  const from = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæ';
  const to = 'aaaaaaceeeeiiiinooooouuuuyyoa';
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    final index = from.indexOf(char);
    buffer.write(index < 0 ? char : to[index]);
  }
  return buffer.toString();
}

/// Whether [model] is what a seller types on the models page: its name, its
/// generation ("clio iv" or "clio 4"), a year it was made in, or several.
bool _modelMatches(VehicleModelOption model, String query) {
  String plain(String text) =>
      foldListingText(text).replaceAll(RegExp('[^a-z0-9]'), '');
  const roman = ['i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii', 'ix', 'x'];

  final name = plain(model.name);
  final generation = plain(model.generation ?? '');
  final number = roman.indexOf(generation) + 1;

  bool matches(String word) {
    if (name.contains(word)) return true;
    if (generation.isNotEmpty) {
      // "i" is not "iv": a numeral is typed whole, a code from its start.
      if (number > 0 ? generation == word : generation.startsWith(word)) {
        return true;
      }
      if (number > 0 && '$number' == word) return true;
    }
    final year = word.length == 4 ? int.tryParse(word) : null;
    final from = model.yearFrom;
    return year != null &&
        from != null &&
        year >= from &&
        year <= (model.yearTo ?? year);
  }

  return name.contains(plain(query)) ||
      query.split(RegExp(r'\s+')).map(plain).every(matches);
}

/// Opens the category list; the chosen one, or null when backed out.
Future<CatalogueCategory?> pickListingCategory(
  BuildContext context, {
  String? selectedId,
}) => Navigator.of(context).push(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _CategoryPickerPage(selectedId: selectedId),
  ),
);

/// Opens the makes and their models; the whole new list, or null when
/// backed out.
Future<List<ListingFitment>?> pickListingVehicles(
  BuildContext context, {
  required List<ListingFitment> selected,
}) => Navigator.of(context).push(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _VehiclePickerPage(initial: selected),
  ),
);

class _SearchField extends StatelessWidget {
  const _SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: TextField(
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: sellerInputDecoration(
          icon: Icons.search_rounded,
          hint: hint,
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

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
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(l10n.listingCatalogueFailed, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(l10n.sellerRetry)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category

class _CategoryPickerPage extends ConsumerStatefulWidget {
  const _CategoryPickerPage({this.selectedId});

  final String? selectedId;

  @override
  ConsumerState<_CategoryPickerPage> createState() =>
      _CategoryPickerPageState();
}

class _CategoryPickerPageState extends ConsumerState<_CategoryPickerPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final categories = ref.watch(listingCategoriesProvider);

    return Scaffold(
      backgroundColor: SellerColors.page,
      appBar: AppBar(
        backgroundColor: SellerColors.page,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.listingCategoryPick),
      ),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _LoadFailed(
          onRetry: () => ref.invalidate(listingCategoriesProvider),
        ),
        data: (all) {
          final query = foldListingText(_query.trim());
          bool matches(CatalogueCategory category) =>
              query.isEmpty ||
              foldListingText(category.name(lang)).contains(query);

          final groups = [
            for (final group in CategoryGroup.of(all))
              if (matches(group.parent))
                group
              else if (group.choices.where(matches).toList() case final children
                  when children.isNotEmpty)
                CategoryGroup(group.parent, children),
          ];

          return Column(
            children: [
              _SearchField(
                hint: l10n.listingCategorySearch,
                onChanged: (value) => setState(() => _query = value),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final group in groups) ...[
                      if (group.children.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                          child: Text(
                            group.parent.name(lang),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: SellerColors.muted,
                            ),
                          ),
                        ),
                      for (final category in group.choices)
                        ListTile(
                          title: Text(category.name(lang)),
                          trailing: category.id == widget.selectedId
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: SellerColors.purple,
                                )
                              : null,
                          onTap: () => Navigator.of(context).pop(category),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vehicles

class _VehiclePickerPage extends ConsumerStatefulWidget {
  const _VehiclePickerPage({required this.initial});

  final List<ListingFitment> initial;

  @override
  ConsumerState<_VehiclePickerPage> createState() => _VehiclePickerPageState();
}

class _VehiclePickerPageState extends ConsumerState<_VehiclePickerPage> {
  /// In the order they were picked.
  late final List<ListingFitment> _selected = [...widget.initial];
  VehicleMakeOption? _make;
  var _query = '';

  void _toggle(VehicleMakeOption make, VehicleModelOption model) {
    final fitment = ListingFitment.of(make, model);
    setState(() {
      if (!_selected.remove(fitment)) _selected.add(fitment);
    });
  }

  /// From a make's models back to the makes.
  void _back() => setState(() {
    _make = null;
    _query = '';
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final make = _make;

    return PopScope(
      canPop: make == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: SellerColors.page,
        appBar: AppBar(
          backgroundColor: SellerColors.page,
          surfaceTintColor: Colors.transparent,
          title: Text(make?.name ?? l10n.listingVehiclesTitle),
          leading: make == null ? null : BackButton(onPressed: _back),
        ),
        body: make == null ? _makes(l10n) : _models(l10n, make),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            // The button fills the height it is given: only its own here.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SellerPrimaryButton(
                  text: l10n.listingVehiclesDone(_selected.length),
                  leadingIcon: Icons.check_rounded,
                  onPressed: () => Navigator.of(context).pop(_selected),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _makes(AppLocalizations l10n) {
    final makes = ref.watch(listingMakesProvider);
    return makes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          _LoadFailed(onRetry: () => ref.invalidate(listingMakesProvider)),
      data: (all) {
        final query = foldListingText(_query.trim());
        final shown = [
          for (final make in all)
            if (query.isEmpty || foldListingText(make.name).contains(query))
              make,
        ];
        return Column(
          children: [
            _SearchField(
              key: const ValueKey('makes'),
              hint: l10n.listingVehiclesSearchMakes,
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final make in shown)
                    ListTile(
                      title: Text(make.name),
                      subtitle: switch (_selected
                          .where((fitment) => fitment.makeId == make.id)
                          .length) {
                        0 => null,
                        final count => Text(
                          l10n.listingVehiclesSelected(count),
                          style: const TextStyle(color: SellerColors.purple),
                        ),
                      },
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => setState(() {
                        _make = make;
                        _query = '';
                      }),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _models(AppLocalizations l10n, VehicleMakeOption make) {
    final models = ref.watch(listingModelsProvider(make.id));
    return models.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _LoadFailed(
        onRetry: () => ref.invalidate(listingModelsProvider(make.id)),
      ),
      data: (all) {
        if (all.isEmpty) {
          return Center(child: Text(l10n.listingVehiclesNone));
        }
        final query = _query.trim();
        final shown = [
          for (final model in all)
            if (_modelMatches(model, query)) model,
        ];
        return Column(
          children: [
            _SearchField(
              key: ValueKey('models-${make.id}'),
              hint: l10n.listingVehiclesSearchModels,
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.listingVehiclesNoMatch,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView(
                      children: [
                        for (final model in shown)
                          CheckboxListTile(
                            value: _selected.any(
                              (fitment) => fitment.modelId == model.id,
                            ),
                            onChanged: (_) => _toggle(make, model),
                            activeColor: SellerColors.purple,
                            title: Text(
                              [model.name, ?model.generation].join(' '),
                            ),
                            subtitle: switch ((model.yearFrom, model.yearTo)) {
                              (final int from, final int to) => Text(
                                '$from–$to',
                              ),
                              (final int from, null) => Text('$from–'),
                              _ => null,
                            },
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
