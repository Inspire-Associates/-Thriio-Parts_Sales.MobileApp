import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart'
    show formatMoney;
import '../../../listings/presentation/screens/listing_editor_screen.dart'
    show listingPriceError, parsePriceCents, priceText;
import '../../../listings/presentation/widgets/listing_widgets.dart'
    show listingConditionLabel;
import '../../../listings/domain/seller_listing.dart' show ListingField;
import '../../domain/ai_identification.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_step_bar.dart';
import '../widgets/ai_top_bar.dart';
import '../widgets/price_range_bar.dart';
import 'ai_results_screen.dart' show AiResultsRequest;

/// Whether the part can go on sale as it is.
class ListingCheck {
  const ListingCheck({this.unmatched = const [], this.missing = const {}});

  /// Ticked, but not in the catalogue: the listing goes out without them.
  final List<CompatibleVehicle> unmatched;

  /// Needed before it can be published.
  final Set<ListingField> missing;
}

/// "Set Your Price": what similar parts sell for, and the price the AI
/// suggests. It can be typed over where it stands, or dragged along the price
/// range; the button goes on to the preview with it.
class PriceRecommendationScreen extends StatefulWidget {
  const PriceRecommendationScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onContinue,
    this.check,
    this.onBack,
  });

  /// Its back button is replaced by one that keeps the price.
  final AiTopBar topBar;

  /// Its result has a price.
  final AiResultsRequest request;

  /// Both with the chosen price in the details.
  final ValueChanged<AiResultsRequest> onContinue;
  final ValueChanged<AiResultsRequest>? onBack;

  /// Null while it runs; going on waits for it.
  final ListingCheck? check;

  @override
  State<PriceRecommendationScreen> createState() =>
      _PriceRecommendationScreenState();
}

class _PriceRecommendationScreenState extends State<PriceRecommendationScreen> {
  final _priceKey = GlobalKey();
  final _text = TextEditingController();
  final _focus = FocusNode();

  /// The price to publish with: the seller's, or the suggested one. Null while
  /// the field holds none.
  late int? _cents = _firstCents;

  /// "Continue" was tapped without a price.
  var _showError = false;

  int get _firstCents =>
      widget.request.details.priceCents ?? _price.suggestedCents;

  PriceSuggestion get _price => widget.request.result.price!;

  String get _lang => Localizations.localeOf(context).languageCode;

  /// Whole euros without the cents.
  String _money(int cents) =>
      formatMoney(cents, _lang, decimals: cents % 100 == 0 ? 0 : 2);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_text.text.isEmpty && _cents != null) _write(_cents!);
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _write(int cents) => _text.text = cents % 100 == 0
      ? '${cents ~/ 100}'
      : priceText(cents, _lang);

  /// From the price range, or back to the suggestion.
  void _choose(int cents) {
    _focus.unfocus();
    setState(() {
      _cents = cents;
      _showError = false;
      _write(cents);
    });
  }

  /// The rest of the page follows the field, as far as it holds a price.
  void _typed(String text) => setState(() {
    final valid = listingPriceError(AppLocalizations.of(context), text) == null;
    _cents = valid ? parsePriceCents(text) : null;
    if (valid) _showError = false;
  });

  AiResultsRequest _answer(int cents) => widget.request.withDetails(
    widget.request.details.copyWith(priceCents: cents),
  );

  void _continue() {
    final cents = _cents;
    if (cents == null) {
      setState(() => _showError = true);
      _focus.requestFocus();
      return showAiCard(_priceKey, always: true);
    }
    _focus.unfocus();
    widget.onContinue(_answer(cents));
  }

  /// A price of the seller's own goes along; the suggested one isn't theirs
  /// until they go on with it.
  void _back() {
    final cents = _cents;
    widget.onBack?.call(
      cents == null || cents == _firstCents ? widget.request : _answer(cents),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bar = widget.topBar;
    final missing = widget.check?.missing.isNotEmpty ?? false;
    return PopScope(
      // The phone's own back must not lose the seller's price either.
      canPop: _cents == null || _cents == _firstCents,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AiResultsFrame(
        topBar: AiTopBar(logo: bar.logo, onBack: _back),
        step: AiAddStep.publish,
        icon: const Icon(Icons.sell_outlined, color: AiColors.violet, size: 44),
        title: l10n.priceTitle,
        body: l10n.priceBody,
        cards: [
          _part(l10n),
          _market(l10n),
          _suggested(l10n),
          _range(l10n),
          ..._notes(l10n),
          AiNote(
            title: l10n.priceTipTitle,
            body: l10n.priceTip(_money(_price.suggestedCents)),
          ),
        ],
        useIcon: missing ? Icons.edit_note_rounded : Icons.check_rounded,
        useLabel: missing
            ? l10n.publishAddMissing
            : _cents == null
            ? l10n.loginContinue
            : l10n.priceContinue(_money(_cents!)),
        busy: widget.check == null,
        onUse: _continue,
      ),
    );
  }

  // ---- the part

  Widget _part(AppLocalizations l10n) {
    final request = widget.request;
    final photos = request.photos;
    final condition = request.details.condition;
    return AiCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 155,
            child: AspectRatio(
              aspectRatio: 1.2,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: photos.isEmpty
                    ? const SizedBox.shrink()
                    : ExcludeSemantics(child: AiPartPhoto(photos.first)),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            flex: 190,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 7,
              children: [
                Text(
                  request.fullTitle.replaceFirst(' (', '\n('),
                  style: aiHeadingStyle.copyWith(fontSize: 17, height: 1.2),
                ),
                AiBrand(name: request.details.brand, logo: request.brandLogo),
                AiOemPill(request.details.oemNumber),
                if (condition != null)
                  AiPill(
                    color: AiColors.greenSoft,
                    icon: const AiCheck(radius: 8.5),
                    child: Text(
                      l10n.priceCondition(
                        listingConditionLabel(l10n, condition),
                      ),
                      style: aiValueStyle.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---- what similar parts sell for

  Widget _market(AppLocalizations l10n) => AiCard(
    child: Column(
      children: [
        AiCardTitle(icon: Icons.bar_chart_rounded, text: l10n.priceMarket),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 7,
            children: [
              _tile(Icons.sell_outlined, l10n.priceLowest, _price.lowestCents),
              _tile(
                Icons.bar_chart_rounded,
                l10n.priceAverage,
                _price.averageCents,
                highlighted: true,
              ),
              _tile(
                Icons.trending_up_rounded,
                l10n.priceHighest,
                _price.highestCents,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _tile(
    IconData icon,
    String label,
    int cents, {
    bool highlighted = false,
  }) => Expanded(
    child: MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        decoration: BoxDecoration(
          color: highlighted ? AiColors.lavender : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: highlighted ? null : Border.all(color: AiColors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: AiColors.violet, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: aiValueStyle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _money(cents),
                style: aiHeadingStyle.copyWith(
                  fontSize: 19,
                  color: highlighted ? AiColors.violet : AiColors.navy,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // ---- the price

  Widget _suggested(AppLocalizations l10n) {
    final condition = widget.request.details.condition;
    final suggested = _cents == _price.suggestedCents;
    return AiCard(
      key: _priceKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: suggested
                ? Icons.workspace_premium_outlined
                : Icons.sell_outlined,
            text: suggested ? l10n.priceSuggested : l10n.priceYours,
            color: AiColors.violet,
            trailing: Tooltip(
              message: l10n.priceSuggestedInfo,
              triggerMode: TooltipTriggerMode.tap,
              showDuration: const Duration(seconds: 5),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: AiColors.waiting,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _field(l10n),
              if (suggested)
                AiPill(
                  color: AiColors.greenSoft,
                  icon: const Icon(
                    Icons.speed_rounded,
                    color: AiColors.green,
                    size: 20,
                  ),
                  child: Text(
                    l10n.priceBest,
                    style: aiValueStyle.copyWith(
                      color: AiColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (_showError) ...[
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              child: Text(
                listingPriceError(l10n, _text.text) ?? '',
                style: aiValueStyle.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                ),
              ),
            ),
          ],
          if (!suggested)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  '${l10n.priceSuggested}: ${_money(_price.suggestedCents)}',
                  style: aiValueStyle.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () => _choose(_price.suggestedCents),
                  child: Text(l10n.priceUseSuggested),
                ),
              ],
            )
          else
            const SizedBox(height: 8),
          Text(
            condition == null
                ? l10n.priceEstimate(_price.similarListings)
                : l10n.priceEstimateCondition(
                    _price.similarListings,
                    listingConditionLabel(l10n, condition),
                  ),
            style: aiValueStyle.copyWith(
              color: AiColors.text,
              fontSize: 14,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  /// The price itself, typed over where it stands.
  Widget _field(AppLocalizations l10n) {
    final style = aiHeadingStyle.copyWith(
      fontSize: 28,
      color: const Color(0xFF2E00B8),
    );
    final euro = ExcludeSemantics(child: Text('€', style: style));
    final before = !_money(0).endsWith('€');
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => Container(
        padding: const EdgeInsets.fromLTRB(18, 3, 6, 3),
        decoration: BoxDecoration(
          color: AiColors.lavender,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _showError
                ? Theme.of(context).colorScheme.error
                : AiColors.violet,
            width: _focus.hasFocus ? 2 : 1.2,
          ),
        ),
        child: child,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (before) euro,
          Flexible(
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 36),
                child: Semantics(
                  label: l10n.priceOwn,
                  child: TextFormField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: _typed,
                    onTapOutside: (_) => _focus.unfocus(),
                    style: style,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!before) ...[const SizedBox(width: 6), euro],
          // The field beside it says what it is.
          ExcludeSemantics(
            child: IconButton(
              onPressed: _focus.requestFocus,
              icon: const Icon(
                Icons.edit_outlined,
                color: AiColors.violet,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- what to know before publishing

  /// Only when there is something to say.
  List<Widget> _notes(AppLocalizations l10n) {
    final missing = widget.check?.missing ?? const {};
    final unmatched = widget.check?.unmatched ?? const [];
    return [
      for (final note in [
        if (missing.isNotEmpty)
          l10n.publishMissing(
            [for (final field in missing) _fieldName(l10n, field)].join(', '),
          ),
        if (unmatched.isNotEmpty)
          l10n.publishUnmatched(
            [for (final vehicle in unmatched) vehicle.name].join(', '),
          ),
      ])
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1D6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            note,
            style: aiValueStyle.copyWith(
              color: const Color(0xFF7A4800),
              fontSize: 14,
              height: 1.3,
            ),
          ),
        ),
    ];
  }

  String _fieldName(AppLocalizations l10n, ListingField field) =>
      switch (field) {
        ListingField.title => l10n.addPartNameLabel,
        ListingField.description => l10n.listingDescriptionLabel,
        ListingField.category => l10n.listingCategoryLabel,
        ListingField.price => l10n.aiResultsPrice,
        ListingField.condition => l10n.listingConditionLabel,
        ListingField.brand => l10n.listingBrandLabel,
        ListingField.oemNumber => l10n.aiResultsOem,
        ListingField.fitment => l10n.publishVehicles,
        ListingField.photos => l10n.publishPhotos,
        ListingField.packaging => l10n.packagingTitle,
      };

  Widget _range(AppLocalizations l10n) => AiCard(
    child: Column(
      children: [
        AiCardTitle(icon: Icons.tune_rounded, text: l10n.priceRange),
        const SizedBox(height: 8),
        PriceRangeBar(
          price: _price,
          cents: _cents ?? _price.suggestedCents,
          money: _money,
          onChanged: _choose,
        ),
      ],
    ),
  );
}
