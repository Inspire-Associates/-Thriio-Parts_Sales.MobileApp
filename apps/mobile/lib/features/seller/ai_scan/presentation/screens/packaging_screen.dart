import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_step_bar.dart';
import '../widgets/ai_top_bar.dart';
import '../widgets/packaging_fields.dart';
import 'ai_results_screen.dart' show AiResultsRequest;

const _assets = 'assets/images/packaging/';

/// "Packaging Information": the size and weight of the parcel, and how the
/// part is packed. The sizes and weight are required to continue; saving for
/// later does not need them.
class PackagingScreen extends StatefulWidget {
  const PackagingScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onContinue,
    required this.onSaveForLater,
    this.onBack,
    this.saving = false,
  });

  final AiTopBar topBar;
  final AiResultsRequest request;

  /// All three get the request with what the seller filled in, which may be
  /// nothing. [onContinue] waits while a number can't be right.
  final ValueChanged<AiResultsRequest> onContinue;
  final ValueChanged<AiResultsRequest> onSaveForLater;
  final ValueChanged<AiResultsRequest>? onBack;

  /// The draft is being saved: the buttons wait.
  final bool saving;

  @override
  State<PackagingScreen> createState() => _PackagingScreenState();
}

class _PackagingScreenState extends State<PackagingScreen> {
  final _form = GlobalKey<FormState>();
  late var _packaging = widget.request.details.packaging;

  AiResultsRequest get _answer => widget.request.withDetails(
    widget.request.details.copyWith(packaging: _packaging),
  );

  void _back() {
    if (!widget.saving) widget.onBack?.call(_answer);
  }

  void _continue() {
    FocusManager.instance.primaryFocus?.unfocus();
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isEmpty) return widget.onContinue(_answer);
    Scrollable.ensureVisible(
      invalid.first.context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bar = widget.topBar;
    return PopScope(
      // The phone's own back must not lose what was filled in.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Form(
        key: _form,
        // An error goes as soon as its field is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: AiResultsFrame(
          topBar: AiTopBar(
            logo: bar.logo,
            onBack: _back,
            onNotifications: bar.onNotifications,
            onCart: bar.onCart,
            cartCount: bar.cartCount,
          ),
          step: AiAddStep.packaging,
          icon: Image.asset('${_assets}package.png', height: 35),
          title: l10n.packagingTitle,
          body: l10n.packagingBody,
          art: Image.asset('${_assets}box.png', width: 183),
          artInset: 119,
          cards: [
            _part(),
            PackagingFields(
              initial: _packaging,
              onChanged: (packaging) => _packaging = packaging,
            ),
          ],
          editIcon: Icons.bookmark_border_rounded,
          editLabel: l10n.packagingSaveLater,
          useLabel: l10n.packagingContinue,
          busy: widget.saving,
          onEdit: () {
            FocusManager.instance.primaryFocus?.unfocus();
            widget.onSaveForLater(_answer);
          },
          onUse: _continue,
        ),
      ),
    );
  }

  // ---- the part

  Widget _part() {
    final request = widget.request;
    final photos = request.photos;
    return AiCard(
      child: Row(
        children: [
          Expanded(
            flex: 168,
            child: AspectRatio(
              aspectRatio: 1.75,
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
            flex: 180,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
