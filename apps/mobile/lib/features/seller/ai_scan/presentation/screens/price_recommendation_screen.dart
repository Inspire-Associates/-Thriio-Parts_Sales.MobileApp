import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart'
    show formatMoney;
import '../../../listings/presentation/screens/listing_editor_screen.dart'
    show listingPriceError, parsePriceCents, priceText;
import '../../../listings/presentation/widgets/listing_widgets.dart'
    show listingConditionLabel;
import '../../../registration/presentation/widgets/seller_ui.dart'
    show SellerTextField;
import '../../domain/ai_identification.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_top_bar.dart';
import '../widgets/price_range_bar.dart';
import 'ai_results_screen.dart' show AiResultsRequest;

/// "AI Price Recommendation": what similar parts sell for and the price the
/// AI suggests. "Set My Own Price" opens a field on this screen and unlocks
/// the price range: another price is typed, or dragged along it.
class PriceRecommendationScreen extends StatefulWidget {
  const PriceRecommendationScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onDone,
    this.onBack,
  });

  /// Its back button is replaced by one that leaves the field first.
  final AiTopBar topBar;

  /// Its result has a price.
  final AiResultsRequest request;

  /// With the chosen price in its details.
  final ValueChanged<AiResultsRequest> onDone;
  final VoidCallback? onBack;

  @override
  State<PriceRecommendationScreen> createState() =>
      _PriceRecommendationScreenState();
}

class _PriceRecommendationScreenState extends State<PriceRecommendationScreen> {
  final _form = GlobalKey<FormState>();
  final _priceKey = GlobalKey();
  final _fieldKey = GlobalKey();
  final _own = TextEditingController();
  var _editing = false;

  /// Dragged or typed while editing; null for the suggested price.
  int? _chosen;

  PriceSuggestion get _price => widget.request.result.price!;

  String get _lang => Localizations.localeOf(context).languageCode;

  /// Whole euros without the cents.
  String _money(int cents) =>
      formatMoney(cents, _lang, decimals: cents % 100 == 0 ? 0 : 2);

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _setEditing(bool editing) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _editing = editing;
      // The seller may have entered one with the other details.
      _chosen = editing ? widget.request.details.priceCents : null;
      _own.text = priceText(_chosen ?? _price.suggestedCents, _lang);
    });
    // The field and the price range together. No keyboard yet: it would cover
    // the range.
    showAiCard(editing ? _fieldKey : _priceKey, always: editing);
  }

  void _drag(int cents) => setState(() {
    _chosen = cents == _price.suggestedCents ? null : cents;
    _own.text = priceText(cents, _lang);
  });

  /// The marker follows the field, as far as it holds a price.
  void _typed(String text) => setState(() {
    final cents = parsePriceCents(text);
    _chosen = cents == _price.suggestedCents ? null : cents;
  });

  void _use(int cents) => widget.onDone(
    widget.request.withDetails(
      widget.request.details.copyWith(priceCents: cents),
    ),
  );

  void _useOwn() {
    if (_form.currentState!.validate()) _use(parsePriceCents(_own.text)!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bar = widget.topBar;
    return PopScope(
      canPop: !_editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setEditing(false);
      },
      child: AiResultsFrame(
        topBar: AiTopBar(
          logo: bar.logo,
          onBack: _editing ? () => _setEditing(false) : widget.onBack,
          onNotifications: bar.onNotifications,
          onCart: bar.onCart,
          cartCount: bar.cartCount,
          hasNotifications: bar.hasNotifications,
        ),
        icon: const Icon(Icons.sell_outlined, color: AiColors.violet, size: 44),
        title: l10n.priceTitle,
        body: l10n.priceBody,
        cards: [
          _part(l10n),
          _market(l10n),
          _suggested(l10n),
          _range(l10n),
          AiNote(
            title: l10n.priceTipTitle,
            body: l10n.priceTip(_money(_price.suggestedCents)),
          ),
        ],
        editIcon: _editing ? Icons.close_rounded : Icons.edit_outlined,
        editLabel: _editing ? l10n.sellerCancel : l10n.priceSetOwn,
        useLabel: _editing ? l10n.priceUseOwn : l10n.priceUseSuggested,
        onEdit: () => _setEditing(!_editing),
        onUse: _editing ? _useOwn : () => _use(_price.suggestedCents),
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
    return AiCard(
      key: _priceKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: Icons.workspace_premium_outlined,
            text: l10n.priceSuggested,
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AiColors.lavender,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  _money(_price.suggestedCents),
                  style: aiHeadingStyle.copyWith(
                    fontSize: 28,
                    color: const Color(0xFF2E00B8),
                  ),
                ),
              ),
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
          if (_editing) ...[
            SizedBox(key: _fieldKey, height: 14),
            Form(
              key: _form,
              child: SellerTextField(
                label: l10n.priceOwn,
                hint: priceText(_price.suggestedCents, _lang),
                icon: Icons.euro_rounded,
                controller: _own,
                onChanged: _typed,
                required: true,
                textInputAction: TextInputAction.done,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) => listingPriceError(l10n, value),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _range(AppLocalizations l10n) => AiCard(
    child: Column(
      children: [
        AiCardTitle(icon: Icons.tune_rounded, text: l10n.priceRange),
        const SizedBox(height: 8),
        PriceRangeBar(
          price: _price,
          cents: _chosen ?? _price.suggestedCents,
          money: _money,
          onChanged: _editing ? _drag : null,
        ),
      ],
    ),
  );
}
