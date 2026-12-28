import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../listings/domain/seller_listing.dart'
    show minListingTitleLength;
import '../../domain/ai_identification.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_form_fields.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_top_bar.dart';
import 'ai_results_screen.dart' show AiResultsRequest;

/// "OCR Results": the label and what was read from it. "Edit Manually" turns
/// the values into fields on this screen.
class OcrResultsScreen extends StatefulWidget {
  const OcrResultsScreen({
    super.key,
    required this.logo,
    required this.request,
    required this.onUse,
    this.onBack,
    this.onNotifications,
    this.onCart,
    this.cartCount = 0,
  });

  final Widget logo;

  /// Its result has a label.
  final AiResultsRequest request;

  /// Both with the seller's changes.
  final ValueChanged<AiResultsRequest> onUse;
  final ValueChanged<AiResultsRequest>? onBack;
  final VoidCallback? onNotifications;
  final VoidCallback? onCart;
  final int cartCount;

  @override
  State<OcrResultsScreen> createState() => _OcrResultsScreenState();
}

class _OcrResultsScreenState extends State<OcrResultsScreen> {
  final _form = GlobalKey<FormState>();
  final _informationKey = GlobalKey();
  final _oem = TextEditingController();
  final _brand = TextEditingController();
  final _name = TextEditingController();
  late var _request = widget.request;
  var _editing = false;

  OcrReading get ocr => _request.result.ocr!;

  /// The label's wording, until the seller names the part.
  String get _partName =>
      _request.renamed ? _request.details.partName : ocr.partName;

  @override
  void dispose() {
    _oem.dispose();
    _brand.dispose();
    _name.dispose();
    super.dispose();
  }

  void _setEditing(bool editing) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (editing) {
      _oem.text = _request.details.oemNumber;
      _brand.text = _request.details.brand;
      _name.text = _partName;
    }
    setState(() => _editing = editing);
    showAiCard(_informationKey);
  }

  /// Back to what the label says.
  void _reset() {
    setState(() {
      _oem.text = ocr.oemNumber;
      _brand.text = ocr.brand;
      _name.text = ocr.partName;
    });
    // Clears the errors of what was replaced.
    _form.currentState!.validate();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final name = _name.text.trim();
    _request = _request.withDetails(
      _request.details.copyWith(
        oemNumber: _oem.text.trim(),
        brand: _brand.text.trim(),
        // Untouched, the listing keeps the name it has; the label's wording
        // stands for the name the AI gave.
        partName: name == _partName
            ? null
            : name == ocr.partName
            ? _request.result.partName
            : name,
      ),
    );
    _setEditing(false);
  }

  /// Out of the fields first, asking when changes would be lost.
  Future<void> _back() async {
    if (!_editing) return widget.onBack?.call(_request);
    final changed =
        _oem.text != _request.details.oemNumber ||
        _brand.text != _request.details.brand ||
        _name.text != _partName;
    if (changed && !await confirmAiDiscard(context)) return;
    if (mounted) _setEditing(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      // The phone's own back must not lose the changes either.
      canPop: !_editing && identical(_request, widget.request),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AiResultsFrame(
        topBar: AiTopBar(
          logo: widget.logo,
          onBack: _back,
          onNotifications: widget.onNotifications,
          onCart: widget.onCart,
          cartCount: widget.cartCount,
        ),
        icon: _editing ? aiEditIcon : const _OcrIcon(),
        title: _editing ? l10n.aiEditTitle : l10n.ocrResultsTitle,
        body: _editing ? l10n.aiEditBody : l10n.ocrResultsBody,
        cards: [
          _pictures(l10n),
          _information(l10n),
          if (!_editing) AiNote(body: l10n.ocrResultsNote),
        ],
        editIcon: _editing ? Icons.restart_alt_rounded : Icons.edit_outlined,
        editLabel: _editing ? l10n.aiEditReset : l10n.ocrResultsEdit,
        useLabel: _editing ? l10n.accountSaveChanges : l10n.aiResultsUse,
        onEdit: _editing ? _reset : () => _setEditing(true),
        onUse: _editing ? _save : () => widget.onUse(_request),
      ),
    );
  }

  Widget _fields(AppLocalizations l10n) {
    // Goes when another brand is typed.
    final logo = _brand.text == _request.details.brand
        ? _request.brandLogo
        : _brand.text == ocr.brand
        ? ocr.brandLogo
        : null;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          AiFieldRow(
            icon: CupertinoIcons.barcode,
            label: l10n.ocrResultsOem,
            child: AiTextField(
              controller: _oem,
              hint: l10n.listingOemHint,
              capitalization: TextCapitalization.characters,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? l10n.listingRequiredOem : null,
            ),
          ),
          AiFieldRow(
            icon: Icons.apartment_rounded,
            label: l10n.aiResultsBrand,
            child: AiTextField(
              controller: _brand,
              hint: l10n.listingBrandHint,
              capitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              prefix: logo == null
                  ? null
                  : Image.asset(logo, height: 20, excludeFromSemantics: true),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.listingRequiredBrand
                  : null,
            ),
          ),
          AiFieldRow(
            icon: Icons.sell_outlined,
            label: l10n.aiResultsPartName,
            child: AiTextField(
              controller: _name,
              maxLines: 2,
              hint: l10n.listingTitleHint,
              capitalization: TextCapitalization.sentences,
              action: TextInputAction.done,
              validator: (value) =>
                  (value ?? '').trim().length < minListingTitleLength
                  ? l10n.listingTooShort(minListingTitleLength)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pictures(AppLocalizations l10n) {
    final label = ocr.labelAsset;
    final photos = _request.photos;
    return AiCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: _editing ? 178 : 235,
            child: AspectRatio(
              aspectRatio: 593 / 369,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Semantics(
                  image: true,
                  label: l10n.ocrResultsLabelPhoto,
                  child: label != null
                      ? Image.asset(label, fit: BoxFit.cover)
                      : photos.isEmpty
                      ? const SizedBox.shrink()
                      : AiPartPhoto(
                          // The seller may have removed photos since.
                          photos.elementAtOrNull(ocr.labelPhoto) ??
                              photos.first,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (_editing)
            Expanded(
              flex: 164,
              child: AiPartSummary(
                title: _request.title,
                category: _request.details.categoryName,
              ),
            )
          else
            Expanded(
              flex: 112,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (photos.isNotEmpty)
                    AspectRatio(
                      aspectRatio: 239 / 192,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ExcludeSemantics(
                          child: AiPartPhoto(photos.first),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _request.title.replaceFirst(' (', '\n('),
                          style: aiHeadingStyle.copyWith(
                            fontSize: 14.5,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const AiCheck(radius: 8.5),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _information(AppLocalizations l10n) {
    final rows = <(IconData, String, Widget)>[
      (
        CupertinoIcons.barcode,
        l10n.ocrResultsOem,
        _Value(
          confirmed: true,
          child: Text(
            _request.details.oemNumber,
            style: aiValueStyle.copyWith(
              color: AiColors.green,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      (
        Icons.apartment_rounded,
        l10n.aiResultsBrand,
        _Value(
          confirmed: true,
          child: AiBrand(
            name: _request.details.brand,
            logo: _request.brandLogo,
          ),
        ),
      ),
      (
        Icons.layers_outlined,
        l10n.aiResultsPartName,
        _Value(child: Text(_partName, style: aiValueStyle)),
      ),
    ];

    return AiCard(
      key: _informationKey,
      child: Column(
        children: [
          AiCardTitle(
            icon: Icons.description_outlined,
            text: _editing ? l10n.aiEditDetails : l10n.ocrResultsInformation,
          ),
          const SizedBox(height: 6),
          if (_editing)
            Padding(padding: const EdgeInsets.all(4), child: _fields(l10n))
          else
            for (final (icon, label, value) in rows)
              MergeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AiColors.line)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 6),
                      Icon(icon, color: AiColors.violet, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 118,
                        child: Text(
                          label,
                          style: aiValueStyle.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(flex: 186, child: value),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// The box around a value: green with a tick when it is [confirmed].
class _Value extends StatelessWidget {
  const _Value({required this.child, this.confirmed = false});

  final Widget child;
  final bool confirmed;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: const EdgeInsets.fromLTRB(10, 4, 7, 4),
    decoration: BoxDecoration(
      color: confirmed ? AiColors.greenSoft : AiColors.lavender,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(child: child),
        if (confirmed) const AiCheck(radius: 8.5),
      ],
    ),
  );
}

/// "OCR" between four corners.
class _OcrIcon extends StatelessWidget {
  const _OcrIcon();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _CornersPainter(),
      child: const SizedBox(
        width: 46,
        height: 43,
        child: Center(
          child: Text(
            'OCR',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: AppTypography.headingFont,
              color: AiColors.navy,
              fontSize: 16.5,
              height: 1,
              letterSpacing: -0.6,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
  );
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = AiColors.navy;
    const inset = 2.0;
    const round = 6.0;
    const arm = 12.0;
    // The top left corner, mirrored to the other three.
    final corner = Path()
      ..moveTo(inset, arm)
      ..lineTo(inset, inset + round)
      ..arcToPoint(
        const Offset(inset + round, inset),
        radius: const Radius.circular(round),
      )
      ..lineTo(arm + 1, inset);
    for (final (x, y) in const [
      (1.0, 1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0)
        ..scale(x, y)
        ..drawPath(corner, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => false;
}
