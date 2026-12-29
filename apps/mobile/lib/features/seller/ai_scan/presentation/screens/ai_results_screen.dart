import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../listings/domain/seller_listing.dart' show ListingFitment;
import '../../domain/ai_identification.dart';
import '../../domain/ai_part_details.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_details_editor.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_step_bar.dart';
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

  AiResultsRequest withDetails(
    AiPartDetails details, {
    List<PartPhoto>? photos,
  }) => AiResultsRequest(
    photos: photos ?? this.photos,
    result: result,
    details: details,
    confirmedVehicles: confirmedVehicles,
    confirmedFitments: confirmedFitments,
  );

  /// The vehicles to list the part for: all of them until the seller unticks
  /// some.
  List<CompatibleVehicle> get tickedVehicles =>
      confirmedVehicles ?? details.suggestedVehicles;
  List<ListingFitment> get tickedFitments =>
      confirmedFitments ?? details.fitments;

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

  /// The logo belongs to the brand that was found, not to another one.
  String? get brandLogo =>
      details.brand == result.brand ? result.brandLogo : null;
}

/// Opens the vehicles; the request with the seller's choice, or null when
/// nothing changed.
typedef EditVehicles = Future<AiResultsRequest?> Function(
  AiResultsRequest request,
);

/// "Review Part": the seller's photos, what the AI read from them, and the
/// vehicles the part fits. The details are fields from the start; a tap on the
/// vehicles opens them.
class AiResultsScreen extends StatefulWidget {
  const AiResultsScreen({
    super.key,
    required this.logo,
    required this.request,
    required this.onUse,
    this.onEditPhotos,
    this.onEditVehicles,
    this.onBack,
  });

  final Widget logo;
  final AiResultsRequest request;

  /// With the seller's changes.
  final ValueChanged<AiResultsRequest> onUse;
  final EditPartPhotos? onEditPhotos;
  final EditVehicles? onEditVehicles;
  final VoidCallback? onBack;

  @override
  State<AiResultsScreen> createState() => _AiResultsScreenState();
}

class _AiResultsScreenState extends State<AiResultsScreen> {
  final _editor = GlobalKey<AiDetailsEditorState>();
  late var _request = widget.request;
  var _selected = 0;

  /// What the AI found, to go back to.
  late final _found = AiPartDetails.of(_request.result);

  /// Whether going back to the photos would lose the seller's changes.
  bool get _edited =>
      !_request.details.sameAs(_found) ||
      _request.confirmedVehicles != null ||
      _request.photos != widget.request.photos;

  Future<void> _back() async {
    if (_edited && !await confirmAiDiscard(context)) return;
    if (!mounted) return;
    if (widget.onBack case final onBack?) return onBack();
    Navigator.of(context).pop();
  }

  Future<void> _reset() async {
    final editor = _editor.currentState!;
    FocusManager.instance.primaryFocus?.unfocus();
    if (editor.differsFromFound && !await _confirmReset()) return;
    if (mounted) editor.reset();
  }

  Future<bool> _confirmReset() async {
    final l10n = AppLocalizations.of(context);
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.aiResetTitle),
        content: Text(l10n.aiResetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.listingKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.aiResetConfirm),
          ),
        ],
      ),
    );
    return reset ?? false;
  }

  void _use() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_editor.currentState!.validate()) widget.onUse(_request);
  }

  Future<void> _openVehicles() async {
    final changed = await widget.onEditVehicles?.call(_request);
    if (changed != null && mounted) setState(() => _request = changed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_edited,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AiResultsFrame(
        topBar: AiTopBar(logo: widget.logo, onBack: _back),
        step: AiAddStep.review,
        icon: const AiChipIcon(size: 44),
        title: l10n.aiResultsTitle,
        body: l10n.aiResultsBody,
        cards: [
          AiFilledBanner(filled: _filled, total: _fieldCount),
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
                    confidence: _request.result.confidence,
                  ),
                ),
              ],
            ),
          ),
          _detailsCard(l10n),
          _vehiclesCard(l10n),
          AiNote(title: l10n.aiResultsEditTitle, body: l10n.aiResultsEditBody),
        ],
        editIcon: Icons.restart_alt_rounded,
        editLabel: l10n.aiEditReset,
        useLabel: l10n.aiResultsUse,
        onEdit: _reset,
        onUse: _use,
      ),
    );
  }

  /// The fields of the details card without the photos: six the AI can fill
  /// in, then the price, the stock and the storage location.
  static const _fieldCount = 9;

  int get _filled => [
    _found.partName,
    _found.brand,
    _found.oemNumber,
    _found.categoryName,
    _found.condition?.name ?? '',
    _found.description,
  ].where((value) => value.isNotEmpty).length;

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

  // ---- the vehicles

  static const _warning = Color(0xFF9A5B00);

  Widget _vehiclesCard(AppLocalizations l10n) {
    final suggested = _request.tickedVehicles;
    final names = [
      for (final vehicle in suggested) vehicle.name,
      for (final fitment in _request.tickedFitments)
        '${fitment.makeName} ${fitment.modelName}',
    ];
    // A wrong vehicle means a return: says so when the AI isn't sure.
    final unsure =
        names.isEmpty || suggested.any((vehicle) => vehicle.confidence < 0.9);
    final color = unsure ? _warning : AiColors.green;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onEditVehicles == null ? null : _openVehicles,
        child: AiCard(
          child: Row(
            children: [
              const SizedBox(width: 4),
              const Icon(
                Icons.directions_car_outlined,
                color: AiColors.violet,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    Text(
                      l10n.reviewVehicles(names.length),
                      style: aiHeadingStyle.copyWith(fontSize: 18, height: 1.2),
                    ),
                    if (names.isNotEmpty)
                      Text(names.join(', '), style: aiValueStyle),
                    if (unsure || suggested.isNotEmpty)
                      AiPill(
                        color: unsure
                            ? const Color(0xFFFFF1D6)
                            : AiColors.greenSoft,
                        icon: Icon(
                          unsure
                              ? Icons.warning_amber_rounded
                              : Icons.check_rounded,
                          color: color,
                          size: 17,
                        ),
                        child: Text(
                          names.isEmpty
                              ? l10n.listingRequiredFitment
                              : unsure
                              ? l10n.reviewVehiclesCheck
                              : l10n.compatibilityHighMatch,
                          style: aiValueStyle.copyWith(
                            color: color,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AiColors.violet,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- the details

  Widget _detailsCard(AppLocalizations l10n) => AiCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiCardTitle(
          icon: Icons.description_outlined,
          text: l10n.aiResultsDetails,
        ),
        const SizedBox(height: 8),
        AiPill(
          color: AiColors.greenSoft,
          icon: const Icon(Icons.auto_awesome, color: AiColors.green, size: 18),
          child: Text(
            l10n.aiEditGenerated,
            style: aiValueStyle.copyWith(
              color: AiColors.green,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.all(4),
          child: AiDetailsEditor(
            key: _editor,
            details: _request.details,
            found: _found,
            brandLogo: _request.brandLogo,
            photos: _request.photos,
            onEditPhotos: widget.onEditPhotos,
            onChanged: (details) =>
                setState(() => _request = _request.withDetails(details)),
            onPhotosChanged: (photos) => setState(() {
              _selected = 0;
              _request = _request.withDetails(_request.details, photos: photos);
            }),
          ),
        ),
      ],
    ),
  );
}
