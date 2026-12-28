import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart'
    show formatMoney;
import '../../../listings/domain/seller_listing.dart' show ListingFitment;
import '../../../listings/presentation/widgets/listing_widgets.dart'
    show listingConditionLabel;
import '../../domain/ai_identification.dart';
import '../../domain/ai_part_details.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_details_editor.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_top_bar.dart';
import 'photo_upload_screen.dart' show PartPhoto;

/// What the results screen opens with.
class AiResultsRequest {
  AiResultsRequest({
    required this.photos,
    required this.result,
    AiPartDetails? details,
    this.confirmedVehicles,
    this.confirmedFitments,
  }) : details = details ?? AiPartDetails.of(result);

  final List<PartPhoto> photos;
  final AiIdentification result;

  /// The result with the seller's changes.
  final AiPartDetails details;

  /// Ticked on the compatibility screen; null until it was answered.
  final List<CompatibleVehicle>? confirmedVehicles;

  /// The same for the vehicles the seller added; null is all of them.
  final List<ListingFitment>? confirmedFitments;

  AiResultsRequest withDetails(AiPartDetails details) => AiResultsRequest(
    photos: photos,
    result: result,
    details: details,
    confirmedVehicles: confirmedVehicles,
    confirmedFitments: confirmedFitments,
  );

  /// The answer of the compatibility screen: its vehicles, and which of them
  /// are ticked.
  AiResultsRequest withVehicles({
    required List<CompatibleVehicle> suggested,
    required List<ListingFitment> fitments,
    required Set<Object> ticked,
  }) => AiResultsRequest(
    photos: photos,
    result: result,
    details: details.copyWith(suggestedVehicles: suggested, fitments: fitments),
    confirmedVehicles: suggested.where(ticked.contains).toList(),
    confirmedFitments: fitments.where(ticked.contains).toList(),
  );

  /// Whether the seller gave the part another name.
  bool get renamed => details.partName != result.partName;

  /// The seller's name for the part, once they changed it.
  String get title => renamed ? details.partName : result.title;

  /// The part in full, e.g. "Headlight Assembly (Left Side)".
  String get fullTitle =>
      renamed ? title : result.compatibility?.partTitle ?? title;

  /// The vehicles to confirm, maybe none any more; null when the AI didn't
  /// look for them.
  VehicleCompatibility? get compatibility => result.compatibility == null
      ? null
      : VehicleCompatibility(
          partTitle: fullTitle,
          vehicles: details.suggestedVehicles,
        );

  /// The logo belongs to the brand that was found, not to another one.
  String? get brandLogo => details.brand == result.brand
      ? result.brandLogo
      : details.brand == result.ocr?.brand
      ? result.ocr?.brandLogo
      : null;
}

/// Back to the page before, with what was changed on this one.
class AiResultsBack {
  const AiResultsBack(this.request);

  final AiResultsRequest request;
}

/// "AI Identification Results": the seller's photos and what the AI read
/// from them. "Edit Details" turns the details into fields on this screen.
class AiResultsScreen extends StatefulWidget {
  const AiResultsScreen({
    super.key,
    required this.logo,
    required this.request,
    required this.onUse,
    this.onEditPhotos,
    this.onBack,
    this.onNotifications,
    this.onCart,
    this.cartCount = 0,
    this.hasNotifications = false,
  });

  final Widget logo;
  final AiResultsRequest request;

  /// With the seller's changes.
  final ValueChanged<AiResultsRequest> onUse;
  final EditPartPhotos? onEditPhotos;
  final VoidCallback? onBack;
  final VoidCallback? onNotifications;
  final VoidCallback? onCart;
  final int cartCount;
  final bool hasNotifications;

  @override
  State<AiResultsScreen> createState() => _AiResultsScreenState();
}

class _AiResultsScreenState extends State<AiResultsScreen> {
  final _editor = GlobalKey<AiDetailsEditorState>();
  final _detailsKey = GlobalKey();
  late var _request = widget.request;
  var _selected = 0;
  var _editing = false;

  void _setEditing(bool editing) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _editing = editing);
    showAiCard(_detailsKey);
  }

  /// Back out of the fields; asks first when changes would be lost.
  Future<void> _leaveEditing() async {
    final changed = _editor.currentState?.changed ?? false;
    if (changed && !await confirmAiDiscard(context)) return;
    if (!mounted) return;
    _setEditing(false);
  }

  void _save() {
    final saved = _editor.currentState?.save();
    if (saved == null) return;
    _request = AiResultsRequest(
      photos: saved.photos,
      result: _request.result,
      details: saved.details,
    );
    _selected = 0;
    _setEditing(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Back while editing leaves the fields, not the screen.
    return PopScope(
      canPop: !_editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveEditing();
      },
      child: AiResultsFrame(
        topBar: AiTopBar(
          logo: widget.logo,
          onBack: _editing ? _leaveEditing : widget.onBack,
          onNotifications: widget.onNotifications,
          onCart: widget.onCart,
          cartCount: widget.cartCount,
          hasNotifications: widget.hasNotifications,
        ),
        icon: _editing ? aiEditIcon : const AiChipIcon(size: 44),
        title: _editing ? l10n.aiEditTitle : l10n.aiResultsTitle,
        body: _editing ? l10n.aiEditBody : l10n.aiResultsBody,
        cards: [
          AiCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 178, child: _gallery(l10n)),
                const SizedBox(width: 10),
                Expanded(
                  flex: 164,
                  child: AiPartSummary(
                    title: _request.title,
                    category: _request.details.categoryName,
                    confidence: _editing ? null : _request.result.confidence,
                  ),
                ),
              ],
            ),
          ),
          _detailsCard(l10n),
          if (!_editing)
            AiNote(
              title: l10n.aiResultsEditTitle,
              body: l10n.aiResultsEditBody,
            ),
        ],
        editIcon: _editing ? Icons.restart_alt_rounded : Icons.edit_outlined,
        editLabel: _editing ? l10n.aiEditReset : l10n.aiResultsEdit,
        useLabel: _editing ? l10n.accountSaveChanges : l10n.aiResultsUse,
        onEdit: _editing
            ? () => _editor.currentState?.reset()
            : () => _setEditing(true),
        onUse: _editing ? _save : () => widget.onUse(_request),
      ),
    );
  }

  Widget _gallery(AppLocalizations l10n) {
    final photos = _request.photos;
    if (photos.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 461 / 297,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox.expand(child: AiPartPhoto(photos[_selected])),
          ),
        ),
        const SizedBox(height: 4),
        // Four fit; more scroll sideways.
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 4.0;
            final width = (constraints.maxWidth - 3 * gap) / 4;
            return SizedBox(
              height: width * 0.8,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: gap),
                itemBuilder: (_, index) => Semantics(
                  button: true,
                  selected: index == _selected,
                  label: l10n.aiResultsPhoto(index + 1),
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = index),
                    child: Container(
                      width: width,
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: index == _selected
                            ? Border.all(color: AiColors.violet, width: 1.6)
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: AiPartPhoto(photos[index]),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ---- the details

  Widget _detailsCard(AppLocalizations l10n) {
    final details = _request.details;
    final lang = Localizations.localeOf(context).languageCode;
    // Says so when the seller still has to add it.
    Widget text(String value) => value.isEmpty
        ? Text(
            l10n.aiResultsMissing,
            style: aiValueStyle.copyWith(color: AiColors.waiting),
          )
        : Text(value, style: aiValueStyle);
    final condition = details.condition;

    final rows = <(IconData, String, Widget)>[
      (Icons.sell_outlined, l10n.addPartNameLabel, text(details.partName)),
      (
        Icons.category_outlined,
        l10n.listingCategoryLabel,
        text(details.categoryName),
      ),
      (
        Icons.apartment_rounded,
        l10n.listingBrandLabel,
        AiBrand(name: details.brand, logo: _request.brandLogo),
      ),
      (CupertinoIcons.barcode, l10n.aiResultsOem, text(details.oemNumber)),
      (
        Icons.verified_user_outlined,
        l10n.listingConditionLabel,
        condition == null
            ? text('')
            : Align(
                alignment: Alignment.centerLeft,
                child: AiPill(
                  color: AiColors.greenSoft,
                  icon: const Icon(
                    Icons.check_rounded,
                    color: AiColors.green,
                    size: 17,
                  ),
                  child: Text(
                    listingConditionLabel(l10n, condition),
                    style: aiValueStyle.copyWith(
                      color: AiColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
      ),
      (
        Icons.euro_rounded,
        l10n.aiResultsPrice,
        text(switch (details.priceCents) {
          final cents? => formatMoney(cents, lang),
          null => '',
        }),
      ),
      (
        Icons.inventory_2_outlined,
        l10n.listingQuantityLabel,
        text('${details.quantity}'),
      ),
      (
        Icons.notes_rounded,
        l10n.listingDescriptionLabel,
        text(details.description),
      ),
      (
        Icons.warehouse_outlined,
        l10n.aiResultsStorage,
        text(details.storageLocation),
      ),
      (
        Icons.directions_car_outlined,
        l10n.listingFitmentSection,
        text(details.vehicleNames.join(', ')),
      ),
      (
        Icons.image_outlined,
        l10n.addPartImagesSection,
        ExcludeSemantics(child: AiPhotoStrip(_request.photos)),
      ),
    ];

    return AiCard(
      key: _detailsKey,
      child: Column(
        children: [
          AiCardTitle(
            icon: Icons.description_outlined,
            text: _editing ? l10n.aiEditDetails : l10n.aiResultsDetails,
          ),
          const SizedBox(height: 6),
          if (_editing)
            Padding(
              padding: const EdgeInsets.all(4),
              child: AiDetailsEditor(
                key: _editor,
                details: details,
                found: AiPartDetails.of(_request.result),
                brandLogo: _request.brandLogo,
                photos: _request.photos,
                onEditPhotos: widget.onEditPhotos,
              ),
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: AiColors.line),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Column(
                children: [
                  for (final (index, (icon, label, value)) in rows.indexed)
                    MergeSemantics(
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 40),
                        padding: const EdgeInsets.fromLTRB(9, 4, 8, 4),
                        decoration: index == 0
                            ? null
                            : const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: AiColors.line),
                                ),
                              ),
                        child: Row(
                          children: [
                            Icon(icon, color: AiColors.violet, size: 23),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 160,
                              child: Text(
                                label,
                                style: aiValueStyle.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(flex: 150, child: value),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
