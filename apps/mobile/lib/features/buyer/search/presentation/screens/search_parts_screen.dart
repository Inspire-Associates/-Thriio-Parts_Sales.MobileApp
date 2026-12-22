import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../marketplace/home/presentation/widgets/home_header.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/part_actions.dart';
import '../../application/part_search_providers.dart';
import '../../application/recent_searches_controller.dart';
import '../../data/part_search.dart';
import '../../data/part_search_repository.dart';
import 'search_results_screen.dart';

const String _assets = 'assets/images/search_parts';

/// The Search tab: one box for words, a sentence or an OEM number (the
/// server tells them apart), with examples and the buyer's recent searches.
class SearchPartsScreen extends ConsumerStatefulWidget {
  const SearchPartsScreen({super.key, this.onSearch});

  /// Runs a search. Defaults to opening [SearchResultsScreen].
  final ValueChanged<PartSearchQuery>? onSearch;

  @override
  ConsumerState<SearchPartsScreen> createState() => _SearchPartsScreenState();
}

class _SearchPartsScreenState extends ConsumerState<SearchPartsScreen> {
  static const double _maxContentWidth = 720;

  /// Waits this long after the last key before asking for suggestions.
  static const Duration _debounce = Duration(milliseconds: 200);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  Timer? _timer;
  String _typed = '';
  List<SearchSuggestion> _suggestions = const [];

  /// Answers to older keystrokes are dropped.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _text.addListener(_onTyped);
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTyped() {
    final typed = _text.text.trim();
    if (typed == _typed) return;
    setState(() {
      _typed = typed;
      if (typed.isEmpty) _suggestions = const [];
    });
    _timer?.cancel();
    if (typed.isEmpty) return;
    _timer = Timer(_debounce, () => _suggest(typed));
  }

  Future<void> _suggest(String typed) async {
    final request = ++_request;
    try {
      final found = await ref
          .read(partSearchRepositoryProvider)
          .suggest(
            typed,
            language: Localizations.localeOf(context).languageCode,
          );
      if (!mounted || request != _request) return;
      setState(() => _suggestions = found);
    } catch (_) {
      // Suggestions are a help: without them, searching still works.
      if (mounted && request == _request) {
        setState(() => _suggestions = const []);
      }
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.buyerHome);
    }
  }

  void _submit() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      _focus.requestFocus();
      return;
    }
    final query = PartSearchQuery(text);
    ref.read(recentSearchesProvider.notifier).add(query);
    _timer?.cancel();
    _focus.unfocus();
    final onSearch = widget.onSearch;
    if (onSearch != null) {
      onSearch(query);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SearchResultsScreen(query: query),
        ),
      );
    }
  }

  /// Fills the field; [run] searches straight away.
  void _use(PartSearchQuery query, {bool run = false}) {
    _text.value = TextEditingValue(
      text: query.text,
      selection: TextSelection.collapsed(offset: query.text.length),
    );
    if (run) {
      _submit();
    } else {
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showCart = ref.watch(cartAvailableProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final recent = ref.watch(recentSearchesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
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
                      if (showCart) ...[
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
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      const _Hero(),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        decoration: _cardDecoration(radius: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SearchField(
                              controller: _text,
                              focusNode: _focus,
                              onSubmit: _submit,
                            ),
                            // Typing: completions, like a web search box.
                            if (_focus.hasFocus && _typed.isNotEmpty)
                              _Suggestions(
                                typed: _typed,
                                recent: [
                                  for (final query in recent)
                                    if (query.text.toLowerCase().startsWith(
                                          _typed.toLowerCase(),
                                        ) &&
                                        !query.sameAs(PartSearchQuery(_typed)))
                                      query,
                                ].take(3).toList(),
                                suggestions: _suggestions,
                                onSearch: (text) =>
                                    _use(PartSearchQuery(text), run: true),
                                onFill: (text) => _use(PartSearchQuery(text)),
                              )
                            else ...[
                              const SizedBox(height: 14),
                              _Examples(onPick: _use),
                              const SizedBox(height: 14),
                              _NaturalBanner(
                                onTap: () => _use(
                                  PartSearchQuery(l10n.searchNaturalExample),
                                ),
                              ),
                              const SizedBox(height: 14),
                              _Recent(
                                searches: recent,
                                onTap: (query) => _use(query, run: true),
                                onRemove: (query) => ref
                                    .read(recentSearchesProvider.notifier)
                                    .remove(query),
                                onClear: () => ref
                                    .read(recentSearchesProvider.notifier)
                                    .clear(),
                              ),
                            ],
                          ],
                        ),
                      ),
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
}

BoxDecoration _cardDecoration({
  Color color = AppColors.surface,
  double radius = 18,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [
    BoxShadow(
      color: AppColors.darkPurple.withValues(alpha: 0.07),
      blurRadius: 12,
      offset: const Offset(0, 3),
    ),
  ],
);

/// Teal magnifier, title and subtitle, and the parts picture on the right.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final pictureWidth = constraints.maxWidth * 0.36;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.search_rounded,
                color: AppColors.accent,
                size: 42,
              ),
            ),
            const SizedBox(width: 8),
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
                        l10n.searchTitle,
                        maxLines: 1,
                        style: AppTypography.pageHeading.copyWith(
                          fontSize: 26,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.searchSubtitle,
                    style: AppTypography.supporting.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: pictureWidth,
              child: Image.asset(
                '$_assets/search_hero.png',
                // The picture's own proportions (401 × 213).
                height: pictureWidth * 213 / 401,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: AppColors.border),
    );

    // No button: the keyboard's search key runs it, like a web search box.
    final field = ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: TextInputAction.search,
        // Autocorrect would "fix" a part number.
        autocorrect: !PartSearchQuery(value.text).looksLikeOemNumber,
        onSubmitted: (_) => onSubmit(),
        style: AppTypography.body.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.searchClearText,
                  onPressed: () {
                    controller.clear();
                    focusNode.requestFocus();
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(
              color: AppColors.secondary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
    return field;
  }
}

/// Completions while typing: matching recent searches, then the server's
/// part numbers, vehicles, categories and part titles. The typed start is
/// plain and the rest bold, as in a web search box. The arrow puts the
/// text in the box to keep typing.
class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.typed,
    required this.recent,
    required this.suggestions,
    required this.onSearch,
    required this.onFill,
  });

  final String typed;
  final List<PartSearchQuery> recent;
  final List<SearchSuggestion> suggestions;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onFill;

  static IconData _icon(SuggestionType type) => switch (type) {
    SuggestionType.oem => Icons.qr_code_2_rounded,
    SuggestionType.vehicle => Icons.directions_car_outlined,
    SuggestionType.category => Icons.category_outlined,
    SuggestionType.part => Icons.search_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String?)>[
      for (final query in recent) (Icons.history_rounded, query.text, null),
      for (final suggestion in suggestions)
        if (!recent.any(
          (query) => query.sameAs(PartSearchQuery(suggestion.text)),
        ))
          (_icon(suggestion.type), suggestion.text, suggestion.detail),
    ];
    // What is typed, as is, when nothing completes it.
    if (!rows.any((row) => row.$2.toLowerCase() == typed.toLowerCase())) {
      rows.insert(0, (Icons.search_rounded, typed, null));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (icon, text, detail) in rows)
            _SuggestionRow(
              icon: icon,
              text: text,
              detail: detail,
              typed: typed,
              onTap: () => onSearch(text),
              onFill: () => onFill(text),
            ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.icon,
    required this.text,
    required this.detail,
    required this.typed,
    required this.onTap,
    required this.onFill,
  });

  final IconData icon;
  final String text;
  final String? detail;
  final String typed;
  final VoidCallback onTap;
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final base = AppTypography.body.copyWith(
      fontSize: 14.5,
      color: AppColors.textPrimary,
    );
    final starts = text.toLowerCase().startsWith(typed.toLowerCase());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const SizedBox(width: 4),
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      starts
                          ? TextSpan(
                              children: [
                                TextSpan(text: text.substring(0, typed.length)),
                                TextSpan(
                                  text: text.substring(typed.length),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            )
                          : TextSpan(text: text),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: base,
                    ),
                    if (detail case final detail?)
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.supporting.copyWith(fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.searchSuggestionFill,
              onPressed: onFill,
              icon: const Icon(
                Icons.north_west_rounded,
                size: 19,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lavender box of example searches; a tap fills the field.
class _Examples extends StatelessWidget {
  const _Examples({required this.onPick});

  /// A sample Toyota alternator reference, to show the format.
  static const String _oemExample = '27060-0D120';

  final ValueChanged<PartSearchQuery> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final examples = [
      (
        l10n.searchExampleAlternator,
        PartSearchQuery(l10n.searchExampleAlternator),
      ),
      (l10n.searchExampleOil, PartSearchQuery(l10n.searchExampleOil)),
      (l10n.searchExampleOem(_oemExample), const PartSearchQuery(_oemExample)),
      (l10n.searchExampleBumper, PartSearchQuery(l10n.searchExampleBumper)),
      (
        l10n.searchExampleAirFilter,
        PartSearchQuery(l10n.searchExampleAirFilter),
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.lavender.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.accent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  l10n.searchExamplesTitle,
                  style: AppTypography.cardHeading.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Flexible(
                flex: 2,
                child: Text(
                  l10n.searchExamplesHint,
                  textAlign: TextAlign.end,
                  style: AppTypography.supporting.copyWith(fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              for (final (label, query) in examples)
                ActionChip(
                  avatar: const Icon(
                    Icons.search_rounded,
                    size: 17,
                    color: AppColors.primary,
                  ),
                  label: Text(label),
                  labelStyle: AppTypography.supporting.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: Color(0xFFE8E8F4)),
                  shape: const StadiumBorder(),
                  onPressed: () => onPick(query),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mint banner: fills in a sample sentence, to show it can be asked that way.
class _NaturalBanner extends StatelessWidget {
  const _NaturalBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              Image.asset(
                '$_assets/natural_language_robot.png',
                width: 52,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.smart_toy_outlined,
                  color: AppColors.darkTeal,
                  size: 40,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.searchNaturalTitle,
                      style: AppTypography.cardHeading.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '“${l10n.searchNaturalExample}”',
                      style: AppTypography.supporting.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent({
    required this.searches,
    required this.onTap,
    required this.onRemove,
    required this.onClear,
  });

  final List<PartSearchQuery> searches;
  final ValueChanged<PartSearchQuery> onTap;
  final ValueChanged<PartSearchQuery> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title on the left, "Clear All" against the right edge.
        Row(
          children: [
            const Icon(
              Icons.history_rounded,
              color: AppColors.primary,
              size: 21,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.searchRecentTitle,
                  style: AppTypography.sectionHeading.copyWith(fontSize: 16),
                ),
              ),
            ),
            if (searches.isNotEmpty)
              // At most half the row, so large text wraps instead of
              // pushing past the edge.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: TextButton(
                  onPressed: onClear,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.darkPurple,
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.only(left: 12, right: 4),
                    textStyle: AppTypography.button.copyWith(fontSize: 13.5),
                  ),
                  child: Text(l10n.searchClearAll, textAlign: TextAlign.end),
                ),
              ),
          ],
        ),
        if (searches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            child: Text(
              l10n.searchRecentEmpty,
              textAlign: TextAlign.center,
              style: AppTypography.supporting,
            ),
          )
        else
          for (final (index, query) in searches.indexed) ...[
            if (index > 0)
              const Divider(height: 1, indent: 66, color: AppColors.border),
            _RecentRow(
              query: query,
              onTap: () => onTap(query),
              onRemove: () => onRemove(query),
            ),
          ],
      ],
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.query,
    required this.onTap,
    required this.onRemove,
  });

  final PartSearchQuery query;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = RecentSearchKind.of(query.text);
    final subtitle = kind == null
        ? (query.looksLikeOemNumber
              ? l10n.searchRecentOem
              : l10n.searchRecentWords)
        : l10n.searchRecentParts(kind.label(l10n));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: kind == null
                  ? Icon(
                      query.looksLikeOemNumber
                          ? Icons.qr_code_scanner_rounded
                          : Icons.search_rounded,
                      color: AppColors.secondary,
                    )
                  : Image.asset(
                      kind.image,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.build_outlined,
                        color: AppColors.secondary,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.schedule_rounded,
              color: AppColors.textSecondary,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    query.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardHeading.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: AppTypography.supporting.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.searchRemoveRecent,
              onPressed: onRemove,
              icon: const Icon(
                Icons.close_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
