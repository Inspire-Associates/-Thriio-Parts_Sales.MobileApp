import 'dart:convert' show jsonEncode;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../ai_scan/domain/ai_identification.dart';
import '../../../ai_scan/domain/ai_part_details.dart';
import '../../../ai_scan/presentation/widgets/ai_analysis_art.dart';
import '../../../ai_scan/presentation/widgets/ai_details_editor.dart';
import '../../../ai_scan/presentation/widgets/ai_results_widgets.dart';
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../../ai_scan/presentation/widgets/packaging_fields.dart';
import '../../../dashboard/presentation/providers/seller_dashboard_providers.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../domain/listing_catalogue.dart';
import '../../domain/seller_listing.dart';
import '../listing_submission.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_pickers.dart';
import '../widgets/listing_widgets.dart';
import 'listing_preview_screen.dart';

/// Highest price the API takes: €100,000.
const int maxListingPriceCents = 10000000;

/// "49,90", "49.90", "1 249" -> cents; null when empty or not a price.
int? parsePriceCents(String text) {
  final cleaned = text
      .replaceAll(RegExp(r'[\s\u00A0\u202F€]'), '')
      .replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) return null;
  return (double.parse(cleaned) * 100).round();
}

/// Why [text] is not a price the API takes, or null.
String? listingPriceError(AppLocalizations l10n, String? text) {
  final cents = parsePriceCents(text ?? '');
  if (cents == null || cents <= 0) return l10n.listingPriceInvalid;
  return cents > maxListingPriceCents ? l10n.listingPriceTooHigh : null;
}

/// Cents as the seller would type them: "49,90" in French, "49.90" else.
String priceText(int cents, String languageCode) {
  final text = (cents / 100).toStringAsFixed(2);
  return languageCode == 'fr' ? text.replaceAll('.', ',') : text;
}

/// "Edit Part Information": the one page where a listing is edited, whether
/// it is a draft or on sale. One that can't be changed any more is shown as
/// it is.
class ListingEditorScreen extends ConsumerWidget {
  const ListingEditorScreen({
    super.key,
    required this.id,
    required this.topBar,
    this.found,
  });

  final String id;

  /// Its back button is replaced by this page's own.
  final AiTopBar topBar;

  /// By the AI, to go back to; null for a part added by hand, or one that
  /// was added earlier.
  final AiIdentification? found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = ref.watch(sellerListingProvider(id));
    // For the name of the category; without the catalogue it is just missing.
    final categories = ref.watch(listingCategoriesProvider);
    final part = listing.value;
    if (part == null) {
      return listing.hasError && !listing.isLoading
          ? SellerLoadError(
              error: listing.error!,
              onRetry: () => ref.invalidate(sellerListingProvider(id)),
            )
          : const SellerLoading();
    }
    if (part.isDraft || part.status == ListingStatus.published) {
      if (categories.isLoading && !categories.hasValue) {
        return const SellerLoading();
      }
      return _Editor(
        key: ValueKey(id),
        initial: part,
        categories: categories.value ?? const [],
        topBar: topBar,
        found: found,
      );
    }

    final l10n = AppLocalizations.of(context);
    return SavedListingPreviewScreen(
      id: id,
      topBar: topBar.withBack(() => _leave(context)),
      found: found,
      title: l10n.listingViewTitle,
      body: switch (part.status) {
        ListingStatus.reserved => l10n.listingBannerReserved,
        ListingStatus.sold => l10n.listingBannerSold,
        _ => l10n.listingBannerArchived,
      },
    );
  }
}

void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.sellerListings);
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    super.key,
    required this.initial,
    required this.categories,
    required this.topBar,
    this.found,
  });

  final SellerListing initial;
  final List<CatalogueCategory> categories;
  final AiTopBar topBar;
  final AiIdentification? found;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

/// A photo that isn't on the listing yet: to show, and to send.
typedef _NewPhoto = ({ListingPhoto photo, PickedListingPhoto file});

class _EditorState extends ConsumerState<_Editor> {
  // Other keys start the fields again.
  var _editor = GlobalKey<AiDetailsEditorState>();
  var _parcel = GlobalKey<FormState>();
  final _detailsCard = GlobalKey();
  final _vehiclesCard = GlobalKey();

  late SellerListing _listing = widget.initial;

  // Made on the first build: the category's name depends on the language.
  late AiPartDetails _saved = _detailsOf(_listing);
  late AiPartDetails _details = _saved;
  late final AiPartDetails? _found = switch (widget.found) {
    final found? => _detailsFound(found),
    null => null,
  };

  /// Photos change on the page first, and on the listing when it is saved.
  final List<_NewPhoto> _newPhotos = [];
  final Set<String> _removedPhotos = {};
  var _nextPhoto = 0;

  var _busy = false;

  /// Going on sale, or staying there: everything must be there.
  var _strict = false;

  bool get _onSale => _listing.status == ListingStatus.published;

  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void didUpdateWidget(_Editor old) {
    super.didUpdateWidget(old);
    if (identical(old.initial, widget.initial)) return;
    // Changed on another page, or by this one: what the seller is typing
    // stays.
    final dirty = _dirty;
    _adopt(widget.initial);
    if (!dirty && _dirty) _restart();
  }

  /// [listing] is what is saved now.
  void _adopt(SellerListing listing) {
    _listing = listing;
    _saved = _detailsOf(listing);
    _removedPhotos.retainAll({for (final photo in listing.photos) photo.id});
  }

  /// The fields as they are saved.
  void _restart() {
    _details = _saved;
    _newPhotos.clear();
    _removedPhotos.clear();
    _strict = false;
    _editor = GlobalKey();
    _parcel = GlobalKey();
  }

  CatalogueCategory? _category(bool Function(CatalogueCategory) test) =>
      widget.categories.where(test).firstOrNull;

  AiPartDetails _detailsOf(SellerListing part) {
    final category = _category((category) => category.id == part.categoryId);
    return AiPartDetails(
      partName: part.title.trim(),
      categoryName:
          category?.name(_lang) ??
          (part.categoryId == null
              ? ''
              : AppLocalizations.of(context).listingCategoryChosen),
      categorySlug: category?.slug,
      categoryId: part.categoryId,
      brand: part.brand?.trim() ?? '',
      oemNumber: part.oemNumber?.trim() ?? '',
      condition: part.condition,
      priceCents: part.priceCents,
      quantity: part.quantity,
      description: part.description.trim(),
      storageLocation: part.storageLocation?.trim() ?? '',
      fitments: part.fitments,
      packaging: part.packaging,
    );
  }

  /// What the AI found, with the catalogue's category; the one on the listing
  /// when the catalogue doesn't have it.
  AiPartDetails _detailsFound(AiIdentification found) {
    final category = _category(
      (category) => category.slug == found.categorySlug,
    );
    return AiPartDetails(
      partName: found.partName,
      categoryName: category?.name(_lang) ?? _saved.categoryName,
      categorySlug: category?.slug ?? _saved.categorySlug,
      categoryId: category?.id ?? _saved.categoryId,
      brand: found.brand,
      oemNumber: found.oemNumber,
      condition: found.condition ?? _saved.condition,
      description: found.description,
    );
  }

  // ---- what changed

  List<ListingPhoto> get _photos => [
    for (final photo in _listing.photos)
      if (!_removedPhotos.contains(photo.id)) photo,
    for (final added in _newPhotos) added.photo,
  ];

  /// What differs from the saved listing, without the photos.
  ListingChanges get _changes {
    T? changed<T>(T? now, T? before) => now == before ? null : now;
    String models(AiPartDetails details) =>
        [for (final fitment in details.fitments) fitment.modelId].join(',');
    String parcel(AiPartDetails details) =>
        jsonEncode(details.packaging.toJson());

    return ListingChanges(
      title: changed(_details.partName, _saved.partName),
      description: changed(_details.description, _saved.description),
      categoryId: changed(_details.categoryId, _saved.categoryId),
      priceCents: changed(_details.priceCents, _saved.priceCents),
      condition: changed(_details.condition, _saved.condition),
      brand: changed(_details.brand, _saved.brand),
      oemNumber: changed(_details.oemNumber, _saved.oemNumber),
      quantity: changed(_details.quantity, _saved.quantity),
      storageLocation: changed(
        _details.storageLocation,
        _saved.storageLocation,
      ),
      packaging: parcel(_details) == parcel(_saved) ? null : _details.packaging,
      fitments: models(_details) == models(_saved) ? null : _details.fitments,
    );
  }

  bool get _dirty =>
      !_changes.isEmpty || _newPhotos.isNotEmpty || _removedPhotos.isNotEmpty;

  /// This page, the pages beneath, the lists and the dashboard.
  void _refresh() {
    ref.invalidate(sellerListingProvider(_listing.id));
    ref.invalidate(sellerListingsProvider);
    ref.invalidate(sellerDashboardProvider);
  }

  /// Above the buttons.
  void _show(String message) {
    if (mounted) showAuthSnackBar(context, message, above: 70);
  }

  // ---- saving

  /// Whether every field is right; shows the first that is not.
  bool _validate({required bool strict}) {
    setState(() => _strict = strict);
    final parcel = _parcel.currentState!.validateGranularly();
    final details = _editor.currentState!.validate(
      strict ? DetailsCheck.sale : DetailsCheck.draft,
    );
    final noPhotos = strict && _photos.isEmpty;
    final noVehicles = strict && _details.fitments.isEmpty;
    if (details && !noPhotos && !noVehicles && parcel.isEmpty) return true;

    // The details scroll to their own first error.
    if (details) {
      final (target, alignment) = noPhotos
          ? (_detailsCard.currentContext, 1.0)
          : noVehicles
          ? (_vehiclesCard.currentContext, 0.3)
          : (parcel.first.context, 0.3);
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 300),
          alignment: alignment,
        );
      }
    }
    if (strict) {
      _show(AppLocalizations.of(context).listingErrorIncomplete);
    }
    return false;
  }

  Future<void> _save({bool publish = false}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final wasOnSale = _onSale;
    if (_busy || !_validate(strict: publish || wasOnSale)) return;
    final l10n = AppLocalizations.of(context);
    if (!publish && !_dirty) {
      return wasOnSale ? _leave(context) : _show(l10n.listingSaved);
    }

    setState(() => _busy = true);
    final result = await saveListing(
      ref.read(sellerListingsRepositoryProvider),
      _listing,
      changes: _changes,
      removedPhotos: {..._removedPhotos},
      newPhotos: [for (final added in _newPhotos) added.file],
      publish: publish,
    );
    if (!mounted) return;

    final problem = result.problem;
    final done = problem == null && wasOnSale;
    setState(() {
      _newPhotos.removeRange(0, result.photosSent);
      _adopt(result.listing);
      // Still busy while the page closes: a second tap must not save again.
      _busy = done;
    });
    _refresh();
    if (done) {
      showAuthSnackBar(context, l10n.editPartSaved);
      _leave(context);
    } else if (problem == null) {
      _show(publish ? l10n.listingPublished : l10n.listingSaved);
    } else if (wasOnSale && _listing.isDraft) {
      _show(l10n.editPartOffSale(listingFailureMessage(l10n, problem)));
    } else {
      _explain(problem);
    }
  }

  void _explain(ListingFailure failure) {
    if (failure.reason == ListingFailureReason.notVerified) {
      _explainVerification();
    } else {
      _show(listingFailureMessage(AppLocalizations.of(context), failure));
    }
  }

  Future<void> _explainVerification() async {
    final l10n = AppLocalizations.of(context);
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.verified_user_outlined),
        title: Text(l10n.listingNotVerifiedTitle),
        content: Text(l10n.listingErrorNotVerified),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.sellerDashSeeVerification),
          ),
        ],
      ),
    );
    if (open == true && mounted) context.push(AppRoutes.sellerStatus);
  }

  // ---- fields

  Future<void> _reset() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_found == null) return setState(_restart);
    final editor = _editor.currentState!;
    if (editor.differsFromFound && !await confirmAiReset(context)) return;
    if (mounted) editor.reset();
  }

  Future<void> _addPhotos() async {
    final l10n = AppLocalizations.of(context);
    final source = await askListingPhotoSource(context);
    if (source == null || !mounted) return;
    final room = maxListingPhotos - _photos.length;

    final List<PickedListingPhoto> picked;
    try {
      picked = await ref
          .read(listingPhotoPickerProvider)
          .pick(source: source, limit: room);
    } on PlatformException {
      return _show(l10n.photoNoAccess);
    } on ListingFailure catch (failure) {
      return _show(listingFailureMessage(l10n, failure));
    }
    if (!mounted) return;
    setState(() {
      for (final file in picked.take(room)) {
        _newPhotos.add((
          photo: ListingPhoto(id: 'new-${_nextPhoto++}', bytes: file.bytes),
          file: file,
        ));
      }
    });
  }

  void _removePhoto(ListingPhoto photo) => setState(() {
    final before = _newPhotos.length;
    _newPhotos.removeWhere((added) => added.photo.id == photo.id);
    if (_newPhotos.length == before) _removedPhotos.add(photo.id);
  });

  Future<void> _addVehicles() async {
    final picked = await pickListingVehicles(
      context,
      selected: _details.fitments,
    );
    if (picked != null && mounted) _setVehicles(picked);
  }

  void _setVehicles(List<ListingFitment> fitments) =>
      setState(() => _details = _details.copyWith(fitments: fitments));

  Future<void> _back() async {
    if (_busy) return;
    if (_dirty && !await confirmAiDiscard(context)) return;
    if (mounted) _leave(context);
  }

  // ---- the page

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final withAi = _found != null;
    final resetLabel = withAi ? l10n.aiEditReset : l10n.editPartUndo;
    final onSale = _onSale;

    // Nothing changes while it is being saved.
    Widget still(Widget child) => IgnorePointer(ignoring: _busy, child: child);

    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AiResultsFrame(
        topBar: widget.topBar.withBack(_back),
        icon: aiEditIcon,
        title: l10n.editPartTitle,
        body: withAi ? l10n.editPartBodyAi : l10n.editPartBody,
        cards: [
          _summary(l10n, withAi),
          still(_detailsFields(l10n)),
          still(_vehicles(l10n)),
          still(
            Form(
              key: _parcel,
              // An error goes as soon as its field is right.
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: PackagingFields(
                initial: _details.packaging,
                isRequired: () => _strict,
                onChanged: (packaging) => setState(
                  () => _details = _details.copyWith(packaging: packaging),
                ),
              ),
            ),
          ),
          // On sale, it is one of the two buttons.
          if (!onSale && (withAi || _dirty))
            TextButton.icon(
              onPressed: _busy ? null : _reset,
              style: TextButton.styleFrom(foregroundColor: AiColors.violet),
              icon: const Icon(Icons.restart_alt_rounded, size: 20),
              label: Text(resetLabel),
            ),
        ],
        editIcon: onSale
            ? Icons.restart_alt_rounded
            : Icons.bookmark_border_rounded,
        editLabel: onSale ? resetLabel : l10n.listingSaveDraft,
        // Also when nothing changed: a value that can't be right is no change,
        // and saving says what is wrong with it.
        onEdit: onSale ? _reset : _save,
        useIcon: onSale ? Icons.check_rounded : Icons.storefront_rounded,
        useLabel: onSale ? l10n.editPartSave : l10n.listingPublish,
        onUse: () => _save(publish: !onSale),
        busy: _busy,
      ),
    );
  }

  Widget _summary(AppLocalizations l10n, bool withAi) {
    final photos = _photos;
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        if (withAi)
          AiPill(
            color: AiColors.greenSoft,
            icon: const Icon(
              Icons.auto_awesome,
              color: AiColors.green,
              size: 18,
            ),
            child: Text(
              l10n.aiEditGenerated,
              style: aiValueStyle.copyWith(
                color: AiColors.green,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Text(
          _details.partName.replaceFirst(' (', '\n('),
          style: aiHeadingStyle.copyWith(fontSize: 22, height: 1.12),
        ),
        if (_details.categoryName.isNotEmpty)
          AiPill(
            icon: const Icon(
              Icons.category_outlined,
              color: AiColors.violet,
              size: 20,
            ),
            child: Text(
              _details.categoryName,
              style: aiValueStyle.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ListingStatusPill(status: _listing.status),
      ],
    );
    return AiCard(
      child: photos.isEmpty
          ? about
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 178,
                  child: AiPhotoGallery(
                    // Other photos start at the first one again.
                    key: ValueKey([for (final p in photos) p.id].join(',')),
                    images: [
                      for (final photo in photos)
                        ListingPicture(photo: photo, size: 200, radius: 0),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(flex: 164, child: about),
              ],
            ),
    );
  }

  Widget _detailsFields(AppLocalizations l10n) => AiCard(
    key: _detailsCard,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiCardTitle(
          icon: Icons.description_outlined,
          text: l10n.editPartDetails,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.all(4),
          child: AiDetailsEditor(
            key: _editor,
            listing: true,
            details: _details,
            found: _found ?? _saved,
            brandLogo: widget.found?.logoOf(_details.brand),
            images: _PhotoTiles(
              photos: _photos,
              error: _strict && _photos.isEmpty
                  ? l10n.listingRequiredPhoto
                  : null,
              onAdd: _addPhotos,
              onRemove: _removePhoto,
            ),
            onChanged: (details) => setState(() => _details = details),
          ),
        ),
      ],
    ),
  );

  Widget _vehicles(AppLocalizations l10n) {
    final fitments = _details.fitments;
    return AiCard(
      key: _vehiclesCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: Icons.directions_car_outlined,
            text: l10n.listingFitmentSection,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                if (fitments.isEmpty)
                  Text(l10n.listingFitmentHint, style: aiValueStyle)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final fitment in fitments)
                        InputChip(
                          label: Text(fitment.label),
                          backgroundColor: AiColors.lavender,
                          side: BorderSide.none,
                          labelStyle: aiValueStyle.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                          onDeleted: () => _setVehicles([
                            for (final other in fitments)
                              if (other != fitment) other,
                          ]),
                          deleteButtonTooltipMessage: l10n.listingFitmentRemove(
                            fitment.label,
                          ),
                        ),
                    ],
                  ),
                if (_strict && fitments.isEmpty)
                  _ErrorText(l10n.listingRequiredFitment),
                AiSmallButton(
                  icon: Icons.add_rounded,
                  label: l10n.listingFitmentAdd,
                  onPressed: _addVehicles,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The photos, each with a button to remove it, and one to add more.
class _PhotoTiles extends StatelessWidget {
  const _PhotoTiles({
    required this.photos,
    required this.error,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ListingPhoto> photos;
  final String? error;
  final VoidCallback onAdd;
  final ValueChanged<ListingPhoto> onRemove;

  static const _size = 72.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (photos.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (index, photo) in photos.indexed)
                SizedBox.square(
                  dimension: _size,
                  child: Stack(
                    children: [
                      ListingPicture(photo: photo, size: _size, radius: 8),
                      if (index == 0) _cover(l10n),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: _remove(l10n, photo),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        if (error case final error?) _ErrorText(error),
        if (photos.length < maxListingPhotos)
          AiSmallButton(
            icon: Icons.add_a_photo_outlined,
            label: l10n.listingPhotoAdd,
            onPressed: onAdd,
          ),
      ],
    );
  }

  /// What buyers see first.
  Widget _cover(AppLocalizations l10n) => PositionedDirectional(
    start: 0,
    end: 0,
    bottom: 0,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      decoration: const BoxDecoration(
        color: AiColors.violet,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          l10n.listingPhotoCover,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );

  /// Small to see, larger to tap.
  Widget _remove(AppLocalizations l10n, ListingPhoto photo) => Semantics(
    button: true,
    child: Tooltip(
      message: l10n.listingPhotoRemove,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onRemove(photo),
        child: const SizedBox.square(
          dimension: 40,
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: EdgeInsets.all(4),
              child: CircleAvatar(
                radius: 11,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close_rounded, color: Colors.white, size: 15),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(color: SellerColors.red, fontSize: 12.5),
  );
}
