import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../listings/domain/seller_listing.dart' show ListingFitment;
import '../../../listings/presentation/widgets/listing_pickers.dart'
    show pickListingVehicles;
import '../../domain/ai_identification.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_top_bar.dart';
import '../widgets/vehicle_compatibility_art.dart';
import 'ai_results_screen.dart' show AiResultsRequest;

/// "Vehicle Compatibility": the vehicles the AI says the part fits, and the
/// ones the seller added. A tap ticks or unticks one; all start
/// ticked. "Edit Compatibility" lets the seller remove and add vehicles on
/// this screen.
class VehicleCompatibilityScreen extends StatefulWidget {
  const VehicleCompatibilityScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onDone,
    this.onBack,
  });

  /// Its back button is replaced by one that leaves the editing first.
  final AiTopBar topBar;

  /// Its result has vehicles.
  final AiResultsRequest request;

  /// Both with the seller's changes.
  final ValueChanged<AiResultsRequest> onDone;
  final ValueChanged<AiResultsRequest>? onBack;

  @override
  State<VehicleCompatibilityScreen> createState() =>
      _VehicleCompatibilityScreenState();
}

/// The list as it was. [ticked] holds vehicles of both kinds.
typedef _Vehicles = ({
  List<CompatibleVehicle> suggested,
  List<ListingFitment> added,
  Set<Object> ticked,
});

class _VehicleCompatibilityScreenState
    extends State<VehicleCompatibilityScreen> {
  final _listKey = GlobalKey();
  late var _suggested = widget.request.details.suggestedVehicles;
  late var _added = widget.request.details.fitments;
  late var _ticked = <Object>{
    ...widget.request.confirmedVehicles ?? _suggested,
    ...widget.request.confirmedFitments ?? _added,
  };
  late final _Vehicles _opened = _now;

  /// What leaving the editing goes back to; null when not editing.
  _Vehicles? _before;

  bool get _editing => _before != null;

  _Vehicles get _now =>
      (suggested: _suggested, added: _added, ticked: {..._ticked});

  bool _changedSince(_Vehicles then) =>
      !listEquals(then.suggested, _suggested) ||
      !listEquals(then.added, _added) ||
      !setEquals(then.ticked, _ticked);

  AiResultsRequest get _answer => widget.request.withVehicles(
    suggested: _suggested,
    fitments: _added,
    ticked: _ticked,
  );

  @override
  void initState() {
    super.initState();
    // Read now, before anything changes.
    _opened;
  }

  void _setEditing(bool editing) {
    setState(() => _before = editing ? _now : null);
    showAiCard(_listKey);
  }

  /// Out of the editing first, asking when changes would be lost.
  Future<void> _back() async {
    final before = _before;
    if (before == null) return widget.onBack?.call(_answer);
    if (_changedSince(before) && !await confirmAiDiscard(context)) return;
    if (!mounted) return;
    _suggested = before.suggested;
    _added = before.added;
    _ticked = before.ticked;
    _setEditing(false);
  }

  void _toggle(Object vehicle) => setState(() {
    if (!_ticked.remove(vehicle)) _ticked.add(vehicle);
  });

  void _remove(Object vehicle) => setState(() {
    _suggested = _suggested.where((other) => other != vehicle).toList();
    _added = _added.where((other) => other != vehicle).toList();
    _ticked.remove(vehicle);
  });

  Future<void> _add() async {
    final picked = await pickListingVehicles(context, selected: _added);
    if (picked == null || !mounted) return;
    setState(() {
      _ticked
        ..removeAll(_added.where((vehicle) => !picked.contains(vehicle)))
        ..addAll(picked.where((vehicle) => !_added.contains(vehicle)));
      _added = picked;
    });
  }

  /// Back to the AI's own vehicles.
  void _reset() => setState(() {
    _suggested = widget.request.result.compatibility?.vehicles ?? const [];
    _added = const [];
    _ticked = {..._suggested};
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bar = widget.topBar;
    return PopScope(
      // The phone's own back must not lose the changes either.
      canPop: !_editing && !_changedSince(_opened),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AiResultsFrame(
        topBar: AiTopBar(
          logo: bar.logo,
          onBack: _back,
          onNotifications: bar.onNotifications,
          onCart: bar.onCart,
          cartCount: bar.cartCount,
          hasNotifications: bar.hasNotifications,
        ),
        icon: _editing
            ? aiEditIcon
            : const Icon(
                Icons.directions_car_outlined,
                color: AiColors.violet,
                size: 44,
              ),
        title: _editing ? l10n.compatibilityEditTitle : l10n.compatibilityTitle,
        body: _editing ? l10n.compatibilityEditBody : l10n.compatibilityBody,
        art: const CompatibilityHeaderArt(),
        titleAboveArt: true,
        cards: [
          AiCard(child: _roomy((roomy) => _part(l10n, roomy))),
          AiCard(
            key: _listKey,
            padding: 8,
            child: _roomy((roomy) => _list(l10n, roomy)),
          ),
          if (!_editing)
            AiNote(
              title: l10n.compatibilityNoteTitle,
              body: l10n.compatibilityNote,
            ),
        ],
        editIcon: _editing ? Icons.restart_alt_rounded : Icons.edit_outlined,
        editLabel: _editing ? l10n.aiEditReset : l10n.compatibilityEdit,
        useLabel: _editing
            ? l10n.accountSaveChanges
            : l10n.compatibilityContinue,
        onEdit: _editing ? _reset : () => _setEditing(true),
        onUse: _editing
            ? () => _setEditing(false)
            : () => widget.onDone(_answer),
      ),
    );
  }

  /// Whether the green pills fit beside the text, or go under it: small
  /// phones and large text.
  Widget _roomy(Widget Function(bool roomy) builder) => LayoutBuilder(
    builder: (context, constraints) => builder(
      constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 325,
    ),
  );

  // ---- the part

  Widget _part(AppLocalizations l10n, bool roomy) {
    final request = widget.request;
    final title = Text(
      // "(Left Side)" goes on its own line.
      request.fullTitle.replaceFirst(' (', '\n('),
      style: aiHeadingStyle.copyWith(fontSize: 16.5, height: 1.2),
    );
    final identified = _GreenPill(l10n.aiResultsIdentified);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 100,
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: request.photos.isEmpty
                  ? const SizedBox.shrink()
                  : ExcludeSemantics(child: AiPartPhoto(request.photos.first)),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          flex: 240,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (roomy)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: identified,
                    ),
                  ],
                )
              else ...[
                title,
                const SizedBox(height: 6),
                identified,
              ],
              const SizedBox(height: 7),
              AiOemPill(request.details.oemNumber),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: AiBrand(
                  name: request.details.brand,
                  logo: request.brandLogo,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---- the vehicles

  Widget _list(AppLocalizations l10n, bool roomy) {
    final highMatch =
        !_editing &&
        _suggested.isNotEmpty &&
        _suggested.every((v) => v.confidence >= 0.9);
    final pill = _GreenPill(l10n.compatibilityHighMatch);
    final rows = [
      for (final vehicle in _suggested)
        _VehicleRow(
          name: vehicle.name,
          years: vehicle.years,
          image: vehicle.imageAsset,
          confidence: vehicle.confidence,
          ticked: _ticked.contains(vehicle),
          roomy: roomy,
          onTap: () => _toggle(vehicle),
          onRemove: _editing ? () => _remove(vehicle) : null,
        ),
      for (final vehicle in _added)
        _VehicleRow(
          name: '${vehicle.makeName} ${vehicle.modelName}',
          years: vehicle.years,
          ticked: _ticked.contains(vehicle),
          roomy: roomy,
          onTap: () => _toggle(vehicle),
          onRemove: _editing ? () => _remove(vehicle) : null,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiCardTitle(
          icon: Icons.directions_car_outlined,
          text: l10n.compatibilityVehicles(_ticked.length),
          fontSize: 16,
          trailing: highMatch && roomy ? pill : null,
        ),
        if (highMatch && !roomy) ...[const SizedBox(height: 6), pill],
        const SizedBox(height: 10),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 8),
            child: Text(
              l10n.compatibilityEmpty,
              style: aiValueStyle.copyWith(color: AiColors.waiting),
            ),
          ),
        Column(spacing: 7, children: rows),
        if (_editing) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.listingFitmentAdd),
              style: OutlinedButton.styleFrom(
                foregroundColor: AiColors.violet,
                side: const BorderSide(color: AiColors.violet),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _VehicleRow extends StatelessWidget {
  const _VehicleRow({
    required this.name,
    required this.years,
    this.image,
    this.confidence,
    required this.ticked,
    required this.roomy,
    required this.onTap,
    this.onRemove,
  });

  final String name;
  final String years;
  final String? image;

  /// Null when the seller added the vehicle.
  final double? confidence;
  final bool ticked;
  final bool roomy;
  final VoidCallback onTap;

  /// Shown instead of the match while editing.
  final VoidCallback? onRemove;

  static const _tint = Color(0xFFF0FDF1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final image = this.image;
    final onRemove = this.onRemove;
    final match = _match(l10n);

    final row = Semantics(
      button: true,
      selected: ticked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(7, 7, 6, 7),
              decoration: BoxDecoration(
                color: ticked ? _tint : Colors.white,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: ticked ? AiColors.check : const Color(0xFFDCD8F2),
                  width: 1.2,
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      flex: 96,
                      child: image == null
                          ? const Icon(
                              Icons.directions_car_outlined,
                              color: AiColors.violet,
                              size: 40,
                            )
                          // The picture's white takes the row's colour.
                          : Image.asset(
                              image,
                              excludeFromSemantics: true,
                              color: ticked ? _tint : Colors.white,
                              colorBlendMode: BlendMode.multiply,
                            ),
                    ),
                    Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: ticked
                          ? const Color(0xFFBFE8C2)
                          : const Color(0xFFDCD8F2),
                    ),
                    Expanded(
                      flex: roomy ? 124 : 180,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: aiHeadingStyle.copyWith(
                              fontSize: 16,
                              height: 1.2,
                            ),
                          ),
                          if (years.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            _fact(
                              const Icon(
                                Icons.calendar_today_outlined,
                                color: AiColors.violet,
                                size: 16,
                              ),
                              years,
                            ),
                          ],
                          if (!roomy && onRemove == null) ...[
                            const SizedBox(height: 6),
                            match,
                          ],
                        ],
                      ),
                    ),
                    if (onRemove != null)
                      IconButton(
                        onPressed: onRemove,
                        tooltip: l10n.listingFitmentRemove(name),
                        icon: const Icon(Icons.delete_outline_rounded),
                        color: AiColors.violet,
                      )
                    else if (roomy) ...[
                      const SizedBox(width: 4),
                      match,
                    ],
                  ],
                ),
              ),
            ),
            if (ticked) const Positioned(top: -6, right: -4, child: AiCheck()),
          ],
        ),
      ),
    );
    // The remove button stays a button of its own.
    return onRemove == null ? MergeSemantics(child: row) : row;
  }

  Widget _fact(Widget icon, String text) => Row(
    children: [
      SizedBox(width: 19, child: Center(child: icon)),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: aiValueStyle.copyWith(fontSize: 14))),
    ],
  );

  Widget _match(AppLocalizations l10n) {
    final confidence = this.confidence;
    if (confidence == null) {
      return AiPill(
        child: Text(
          l10n.compatibilityAdded,
          style: aiValueStyle.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final percent = (confidence.clamp(0.0, 1.0) * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: AiColors.greenSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Ticked(l10n.compatibilityCompatible, size: 14),
          const SizedBox(height: 3),
          Text.rich(
            TextSpan(
              text: '${l10n.aiResultsConfidence} ',
              children: [
                TextSpan(
                  text: '$percent%',
                  style: const TextStyle(
                    color: AiColors.green,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            style: aiValueStyle.copyWith(fontSize: 12.5, letterSpacing: -0.3),
          ),
        ],
      ),
    );
  }
}

class _GreenPill extends StatelessWidget {
  const _GreenPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      AiPill(color: AiColors.greenSoft, child: _Ticked(text, size: 12.5));
}

/// A green tick and its text.
class _Ticked extends StatelessWidget {
  const _Ticked(this.text, {required this.size});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.check_rounded, color: AiColors.green, size: size + 3),
      const SizedBox(width: 3),
      Flexible(
        child: Text(
          text,
          style: aiValueStyle.copyWith(
            color: AiColors.green,
            fontSize: size,
            letterSpacing: -0.3,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}
