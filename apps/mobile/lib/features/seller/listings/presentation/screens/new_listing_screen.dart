import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../ai_scan/presentation/add_part_tab.dart';
import '../../../ai_scan/presentation/screens/photo_upload_screen.dart'
    show PartPhoto;

import '../../../../../app/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/forms/field_pair.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../dashboard/presentation/providers/seller_dashboard_providers.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../../ai_scan/domain/ai_identification.dart';
import '../../../ai_scan/domain/ai_part_details.dart';
import '../../../ai_scan/domain/part_packaging.dart';
import '../../../ai_scan/presentation/widgets/packaging_fields.dart';
import '../../domain/listing_catalogue.dart';
import '../../domain/seller_listing.dart';
import '../listing_submission.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_pickers.dart';
import '../widgets/listing_widgets.dart';
import 'listing_editor_screen.dart';
import 'listing_preview_screen.dart';
import 'part_photo_review_screen.dart' show PhotoReviewRequest;

/// What the AI flow already knows about the part.
class NewListingPrefill {
  const NewListingPrefill({
    required this.photos,
    required this.details,
    this.vehicles = const [],
    this.showMissing = false,
  });

  final List<XFile> photos;
  final AiPartDetails details;

  /// The compatible vehicles the seller ticked, still to be found in the
  /// catalogue.
  final List<CompatibleVehicle> vehicles;

  /// Opened because something is missing: marks it at once.
  final bool showMissing;
}

/// "Manual Part Entry": the whole listing on one page. "Preview Listing"
/// shows it as it will be, and publishes it from there; "Save as Draft" only
/// needs a name. When publishing is refused
/// (seller not verified yet, say) the draft is kept and opened instead.
///
/// Opened from Listings it is empty, and the photos only get the quality
/// check. From the AI flow it starts with a [prefill], and hands the id of the
/// new listing back to it.
class NewListingScreen extends ConsumerStatefulWidget {
  const NewListingScreen({super.key, this.prefill, this.onListed});

  final NewListingPrefill? prefill;

  /// Set when this is a tab of the Add part page, which has the top bar and
  /// handles leaving. Gets the id of the new listing to show, or null when it
  /// was saved for later.
  final ValueChanged<String?>? onListed;

  @override
  ConsumerState<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends ConsumerState<NewListingScreen>
    implements AddPartTab {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _oem = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _description = TextEditingController();
  final _storage = TextEditingController();
  final _pricingKey = GlobalKey();
  final _vehiclesKey = GlobalKey();
  final _photosKey = GlobalKey();

  String? _categoryId;
  ListingCondition? _condition;
  List<ListingFitment> _fitments = const [];

  /// Ticked in the AI flow, but not found in the catalogue.
  List<CompatibleVehicle> _unmatched = const [];
  final List<PickedListingPhoto> _photos = [];

  /// Null until the seller touches it: nothing is said about the parcel.
  PartPackaging? _packaging;

  var _busy = false;

  /// Saving a draft: what is still empty is no error.
  var _drafting = false;

  /// After a first try: photos and vehicles show what is missing.
  var _tried = false;

  /// Set once the listing exists, so leaving no longer asks.
  var _done = false;

  List<TextEditingController> get _controllers => [
    _name,
    _brand,
    _oem,
    _price,
    _quantity,
    _description,
    _storage,
  ];

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers) {
      controller.addListener(_changed);
    }
    if (widget.prefill case final prefill?) _fill(prefill);
  }

  /// What the seller checked, and changed, after the analysis.
  void _fill(NewListingPrefill prefill) {
    final details = prefill.details;
    _name.text = details.partName;
    _brand.text = details.brand;
    _oem.text = details.oemNumber;
    _condition = details.condition;
    _quantity.text = '${details.quantity}';
    _description.text = details.description;
    _storage.text = details.storageLocation;
    _fitments = details.fitments;
    _categoryId = details.categoryId;

    ref.listenManual(listingCategoriesProvider, (_, categories) {
      final found = categories.value
          ?.where((category) => category.slug == details.categorySlug)
          .firstOrNull;
      if (found == null || _categoryId != null) return;
      setState(() => _categoryId = found.id);
    }, fireImmediately: true);

    unawaited(_fillPhotos(prefill));
    unawaited(_fillVehicles(prefill.vehicles));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Not before: how a price is written depends on the language.
      if (details.priceCents case final cents?) {
        _price.text = priceText(cents, _lang);
      } else if (_pricingKey.currentContext case final target?) {
        // The first thing the analysis can't know.
        _reveal(target);
      }
    });
  }

  Future<void> _fillPhotos(NewListingPrefill prefill) async {
    final photos = await readListingPhotos(
      prefill.photos.take(maxListingPhotos),
    );
    if (!mounted) return;
    setState(() {
      _photos.addAll(photos);
      _tried = prefill.showMissing;
    });
    if (!prefill.showMissing) return;
    // Until the categories are there, the chosen one looks missing too.
    try {
      await ref.read(listingCategoriesProvider.future);
    } catch (_) {
      // Shown on the form itself.
    }
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _showInvalid();
  }

  /// Marks what is missing and scrolls to the first of it.
  void _showInvalid() {
    final invalid = _form.currentState?.validateGranularly() ?? const {};
    final target = _photos.isEmpty && !_drafting
        ? _photosKey.currentContext
        : invalid.isNotEmpty
        ? invalid.first.context
        : _fitments.isEmpty && !_drafting
        ? _vehiclesKey.currentContext
        : null;
    if (target != null) _reveal(target);
  }

  void _reveal(BuildContext target) => Scrollable.ensureVisible(
    target,
    duration: const Duration(milliseconds: 400),
    alignment: 0.3,
  );

  /// The vehicles without a match are shown for the seller to add.
  Future<void> _fillVehicles(List<CompatibleVehicle> vehicles) async {
    if (vehicles.isEmpty) return;
    final (:found, :unmatched) = await matchVehicles(
      ref.read(listingCatalogueRepositoryProvider),
      vehicles,
    );
    if (!mounted) return;
    setState(() {
      _fitments = {..._fitments, ...found}.toList();
      _unmatched = unmatched;
    });
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _lang => Localizations.localeOf(context).languageCode;

  bool get _dirty =>
      !_done &&
      // The stock starts at 1: only a change counts.
      (_controllers.any((c) => c != _quantity && c.text.trim().isNotEmpty) ||
          _quantity.text.trim() != '1' ||
          _categoryId != null ||
          _condition != null ||
          _fitments.isNotEmpty ||
          _packaging != null ||
          _photos.isNotEmpty);

  void _show(String message) {
    if (mounted) showAuthSnackBar(context, message);
  }

  // ---- photos

  /// Photos are added on the Photo Upload screen: its Next Step checks them and shows any that need an update. Only the
  /// photos it hands back are added to the part.
  Future<void> _addPhotos() async {
    final l10n = AppLocalizations.of(context);
    final current = [
      for (final photo in _photos)
        XFile.fromData(photo.bytes, name: photo.filename),
    ];
    final names = {
      for (var i = 0; i < current.length; i++) current[i]: _photos[i].filename,
    };
    final reviewed = await context.push<List<PartPhoto>>(
      AppRoutes.sellerPhotoUpload,
      extra: PhotoReviewRequest.captured(current),
    );
    if (reviewed == null || !mounted) return;

    final kept = await readListingPhotos([
      for (final photo in reviewed.take(maxListingPhotos)) photo.file!,
    ], names);
    if (!mounted) return;
    if (kept.isEmpty) {
      _show(
        listingFailureMessage(
          l10n,
          const ListingFailure(ListingFailureReason.invalidImage),
        ),
      );
      return;
    }
    setState(() {
      _photos
        ..clear()
        ..addAll(kept);
    });
  }

  // ---- sending

  /// On to the preview or, with [draft], keeps the part for later.
  Future<void> _submit({bool draft = false}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _drafting = draft;
      _tried = !draft;
    });
    final fieldsOk = _form.currentState?.validate() ?? false;
    if (draft && !fieldsOk) {
      _show(l10n.addPartDraftInvalid);
      _showInvalid();
      return;
    }
    if (!draft && (!fieldsOk || _photos.isEmpty || _fitments.isEmpty)) {
      _show(l10n.listingErrorIncomplete);
      _showInvalid();
      return;
    }

    final part = NewListing(
      title: _name.text,
      description: _description.text,
      categoryId: _categoryId,
      priceCents: parsePriceCents(_price.text),
      condition: _condition,
      brand: _brand.text,
      oemNumber: _oem.text,
      quantity: int.parse(_quantity.text.trim()),
      storageLocation: _storage.text,
      fitments: _fitments,
      photos: [..._photos],
      packaging: _packaging ?? widget.prefill?.details.packaging,
    );
    if (!draft) return _preview(part);

    setState(() => _busy = true);
    final ListingFailure? problem;
    try {
      (listing: _, :problem) = await submitNewListing(
        ref.read(sellerListingsRepositoryProvider),
        part,
        publish: false,
      );
    } on ListingFailure catch (failure) {
      _show(listingFailureMessage(l10n, failure));
      if (mounted) setState(() => _busy = false);
      return;
    }

    ref.invalidate(sellerListingsProvider);
    ref.invalidate(sellerDashboardProvider);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _done = true;
    });
    _show(
      problem == null
          ? l10n.packagingSaved
          : l10n.addPartSavedAsDraft(listingFailureMessage(l10n, problem)),
    );
    if (widget.onListed case final onListed?) return onListed(null);
    _leave();
  }

  /// The preview publishes it. Going back, or "Edit Listing", returns here
  /// with everything still filled in.
  Future<void> _preview(NewListing part) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final answer = await context.push<ListingPreviewAnswer>(
      AppRoutes.sellerListingPreview,
      extra: ListingPreviewRequest(part: part),
    );
    final id = answer?.listingId;
    if (id == null || !mounted) return;
    setState(() => _done = true);
    if (widget.onListed case final onListed?) return onListed(id);
    if (widget.prefill != null) return context.pop(id);
    // Back from the listing goes to where "Add part" was tapped.
    context.pushReplacement(AppRoutes.sellerListingPublished(id));
  }

  // ---- leaving

  @override
  bool get busy => _busy;

  @override
  bool get unsaved => _dirty;

  @override
  bool stepBack() => false;

  Future<bool> _confirmLeave() async {
    if (!_dirty) return true;
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.listingDiscardTitle),
        content: Text(l10n.listingDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.listingKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.listingDiscard),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.sellerListings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final embedded = widget.onListed != null;
    final byHand = widget.prefill == null;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (embedded) return;
        if (!didPop && await _confirmLeave() && mounted) _leave();
      },
      child: Form(
        key: _form,
        // An error goes as soon as its field is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: SellerScaffold(
          embedded: embedded,
          onBack: () async {
            if (await _confirmLeave() && mounted) _leave();
          },
          bottomBar: _buttons(l10n),
          children: [
            SellerPageHeader(
              icon: Icons.inventory_2_outlined,
              title: byHand ? l10n.addPartManualTitle : l10n.addPartTitle,
              subtitle: byHand ? l10n.addPartManualBody : l10n.addPartBody,
              image: SellerAssets.addPartHero,
            ),
            _photosCard(l10n),
            _infoCard(l10n),
            _vehiclesCard(l10n),
            _pricingCard(l10n),
            _detailsCard(l10n),
            // The AI flow has a step of its own for it.
            if (byHand) _packagingSection(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buttons(AppLocalizations l10n) {
    final publish = SellerPrimaryButton(
      text: l10n.previewOpen,
      leadingIcon: Icons.visibility_outlined,
      isLoading: _busy,
      singleLine: widget.prefill == null,
      onPressed: _submit,
    );
    // The AI flow has its own draft button, before this form.
    if (widget.prefill != null) return publish;
    return Row(
      spacing: 10,
      children: [
        Expanded(
          flex: 9,
          child: OutlinedButton(
            onPressed: _busy ? null : () => _submit(draft: true),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 58),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              backgroundColor: SellerColors.card,
              foregroundColor: SellerColors.purple,
              side: const BorderSide(color: SellerColors.purple, width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 8,
                children: [
                  const Icon(Icons.bookmark_border_rounded, size: 22),
                  Text(
                    l10n.addPartSaveDraft,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(flex: 11, child: publish),
      ],
    );
  }

  /// A draft may leave the field empty; what is in it must still be right.
  FormFieldValidator<String> _unlessDraft(FormFieldValidator<String> check) =>
      (value) =>
          _drafting && (value ?? '').trim().isEmpty ? null : check(value);

  void _step(int by) {
    final now = int.tryParse(_quantity.text.trim()) ?? 1;
    _quantity.text = '${(now + by).clamp(1, maxListingQuantity)}';
  }

  Widget _quantityField(AppLocalizations l10n) => Column(
    key: const ValueKey('listing-quantity'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SellerFieldLabel(l10n.listingQuantityLabel, required: true),
      SellerQuantityRow(
        controller: _quantity,
        onStep: _step,
        enabled: !_busy,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: SellerColors.title,
        ),
        decoration: sellerInputDecoration(icon: Icons.inventory_2_outlined),
        buttonColor: SellerColors.purpleSoft,
        iconColor: SellerColors.purple,
        validator: (value) => listingQuantityError(l10n, value),
      ),
    ],
  );

  Widget _infoCard(AppLocalizations l10n) {
    final categories = ref.watch(listingCategoriesProvider);
    final groups = CategoryGroup.of(categories.value ?? const []);

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.view_in_ar_outlined,
            title: l10n.addPartInfoSection,
          ),
          SellerTextField(
            label: l10n.addPartNameLabel,
            hint: l10n.listingTitleHint,
            icon: Icons.sell_outlined,
            controller: _name,
            required: true,
            enabled: !_busy,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) =>
                (value ?? '').trim().length < minListingTitleLength
                ? l10n.listingTooShort(minListingTitleLength)
                : null,
          ),
          const SizedBox(height: 14),
          // One list: each group's name, then the categories in it.
          _Choice<String>(
            label: l10n.listingCategoryLabel,
            icon: Icons.category_outlined,
            value: _categoryId,
            hint: l10n.addPartChoose,
            options: [
              for (final group in groups) ...[
                if (group.children.isNotEmpty) (null, group.parent.name(_lang)),
                for (final item in group.choices) (item.id, item.name(_lang)),
              ],
            ],
            indented: {
              for (final group in groups)
                for (final item in group.children) item.id,
            },
            enabled: !_busy,
            validator: (value) => value == null && !_drafting
                ? l10n.listingRequiredCategory
                : null,
            onChanged: (id) => setState(() => _categoryId = id),
          ),
          const SizedBox(height: 14),
          if (categories.hasError)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => ref.invalidate(listingCategoriesProvider),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.listingCatalogueFailed),
              ),
            ),
          SellerTextField(
            label: l10n.listingBrandLabel,
            hint: l10n.listingBrandHint,
            icon: Icons.local_offer_outlined,
            controller: _brand,
            required: true,
            enabled: !_busy,
            textCapitalization: TextCapitalization.words,
            validator: _unlessDraft(
              (value) => (value ?? '').trim().isEmpty
                  ? l10n.listingRequiredBrand
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          SellerTextField(
            label: l10n.listingOemLabel,
            hint: l10n.listingOemHint,
            icon: Icons.tag_rounded,
            controller: _oem,
            required: true,
            enabled: !_busy,
            textCapitalization: TextCapitalization.characters,
            validator: _unlessDraft(
              (value) =>
                  (value ?? '').trim().isEmpty ? l10n.listingRequiredOem : null,
            ),
          ),
          const SizedBox(height: 14),
          _Choice<ListingCondition>(
            label: l10n.listingConditionLabel,
            icon: Icons.auto_awesome_outlined,
            value: _condition,
            hint: l10n.addPartChoose,
            options: [
              for (final condition in ListingCondition.values)
                (condition, listingConditionLabel(l10n, condition)),
            ],
            required: true,
            enabled: !_busy,
            validator: (value) => value == null && !_drafting
                ? l10n.listingRequiredCondition
                : null,
            onChanged: (value) => setState(() => _condition = value),
          ),
          const SizedBox(height: 14),
          _quantityField(l10n),
          const SizedBox(height: 14),
          // Optional: for a big stock, the place the seller finds it.
          SellerTextField(
            label: l10n.aiResultsStorage,
            hint: l10n.listingStorageHint,
            icon: Icons.warehouse_outlined,
            controller: _storage,
            enabled: !_busy,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) =>
                (value ?? '').trim().length > maxListingStorageLength
                ? l10n.listingStorageTooLong(maxListingStorageLength)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _vehiclesCard(AppLocalizations l10n) {
    return SellerCard(
      key: _vehiclesKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.directions_car_outlined,
            title: l10n.listingFitmentSection,
            subtitle: l10n.listingFitmentHint,
          ),
          if (_fitments.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final fitment in _fitments)
                  InputChip(
                    label: Text(fitment.label),
                    backgroundColor: SellerColors.purpleSoft,
                    side: BorderSide.none,
                    labelStyle: const TextStyle(
                      color: SellerColors.title,
                      fontWeight: FontWeight.w600,
                    ),
                    onDeleted: _busy
                        ? null
                        : () => setState(
                            () => _fitments = [
                              for (final other in _fitments)
                                if (other != fitment) other,
                            ],
                          ),
                    deleteButtonTooltipMessage: l10n.listingFitmentRemove(
                      fitment.label,
                    ),
                  ),
              ],
            ),
          if (_unmatched.isNotEmpty)
            Text(
              l10n.addPartVehiclesUnmatched(
                [for (final vehicle in _unmatched) vehicle.name].join(', '),
              ),
            ),
          if (_tried && _fitments.isEmpty)
            _ErrorText(l10n.listingRequiredFitment),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () async {
                      final picked = await pickListingVehicles(
                        context,
                        selected: _fitments,
                      );
                      if (picked == null || !mounted) return;
                      setState(() {
                        _fitments = picked;
                        _unmatched = const [];
                      });
                    },
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.listingFitmentAdd),
              style: OutlinedButton.styleFrom(
                foregroundColor: SellerColors.purple,
                side: const BorderSide(color: SellerColors.purple),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pricingCard(AppLocalizations l10n) {
    return SellerCard(
      key: _pricingKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.sell_outlined,
            title: l10n.addPartPricingSection,
          ),
          SellerTextField(
            label: l10n.listingPriceLabel,
            hint: priceText(4990, _lang),
            icon: Icons.euro_rounded,
            controller: _price,
            required: true,
            enabled: !_busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _unlessDraft((value) => listingPriceError(l10n, value)),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard(AppLocalizations l10n) {
    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.description_outlined,
            title: l10n.addPartDetailsSection,
          ),
          SellerFieldLabel(l10n.listingDescriptionLabel, required: true),
          TextFormField(
            controller: _description,
            enabled: !_busy,
            minLines: 3,
            maxLines: 8,
            maxLength: maxListingDescriptionLength,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 15, color: SellerColors.title),
            decoration: sellerInputDecoration(
              icon: Icons.notes_rounded,
              hint: l10n.listingDescriptionHint,
            ),
            validator: (value) =>
                !_drafting &&
                    (value ?? '').trim().length < minListingDescriptionLength
                ? l10n.listingTooShort(minListingDescriptionLength)
                : null,
          ),
        ],
      ),
    );
  }

  /// The same cards as the AI flow's packaging step.
  Widget _packagingSection(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
        child: SellerSectionHeader(
          icon: Icons.inventory_2_outlined,
          title: l10n.packagingTitle,
          subtitle: l10n.packagingBody,
        ),
      ),
      IgnorePointer(
        ignoring: _busy,
        child: PackagingFields(
          roomy: true,
          initial: const PartPackaging(options: {}),
          onChanged: (packaging) => setState(() => _packaging = packaging),
          // A draft may be kept with the parcel still to come.
          isRequired: () => !_drafting,
        ),
      ),
    ],
  );

  static const double _tile = 96;

  Widget _photosCard(AppLocalizations l10n) {
    final missing = _tried && _photos.isEmpty;
    // Always open: the capture screen shows, changes and adds the photos.
    final label = _photos.isEmpty
        ? l10n.listingPhotoAdd
        : l10n.listingPhotoEdit;

    return SellerCard(
      key: _photosKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.image_outlined,
            title: l10n.addPartImagesSection,
            subtitle: l10n.addPartImagesHint(maxListingPhotos),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (!_busy)
                Semantics(
                  button: true,
                  label: label,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: _addPhotos,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: _tile,
                      height: _tile,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: SellerColors.purpleSoft,
                        border: Border.all(
                          color: missing
                              ? SellerColors.red
                              : SellerColors.purple,
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_rounded,
                            color: SellerColors.purple,
                            size: 32,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: SellerColors.title,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              for (final (index, photo) in _photos.indexed)
                SizedBox(
                  width: _tile,
                  height: _tile,
                  child: Stack(
                    children: [
                      ListingPicture(
                        photo: ListingPhoto(id: '$index', bytes: photo.bytes),
                        size: _tile,
                        radius: 14,
                      ),
                      if (index == 0)
                        PositionedDirectional(
                          start: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: SellerColors.purple,
                              borderRadius: BorderRadius.circular(20),
                            ),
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
                      if (!_busy)
                        PositionedDirectional(
                          top: 2,
                          end: 2,
                          child: IconButton.filled(
                            tooltip: l10n.listingPhotoRemove,
                            onPressed: () =>
                                setState(() => _photos.removeAt(index)),
                            iconSize: 16,
                            visualDensity: VisualDensity.compact,
                            style: IconButton.styleFrom(
                              backgroundColor: SellerColors.title,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          if (missing) _ErrorText(l10n.listingRequiredPhoto),
        ],
      ),
    );
  }
}

/// A drop-down list of [options] (value, label) with a hint while empty.
/// An option without a value is a heading, shown but not chosen; the
/// [indented] options sit in under theirs. A long list scrolls.
class _Choice<T> extends StatelessWidget implements PairableField {
  const _Choice({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
    this.validator,
    this.enabled = true,
    this.indented = const {},
    bool? required,
  }) : required = required ?? validator != null;

  final String label;
  final IconData icon;
  final T? value;
  final String hint;
  final List<(T?, String)> options;
  final Set<T> indented;
  final ValueChanged<T> onChanged;
  final FormFieldValidator<T>? validator;
  final bool enabled;
  final bool required;

  @override
  Widget pairLabel(BuildContext context) =>
      SellerFieldLabel(label, required: required);

  @override
  Widget build(BuildContext context) {
    final known = options.any((option) => option.$1 == value);
    // Keeps the app's font: a bare style would fall back to the platform's.
    final base = Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!FieldLabelScope.labelHidden(context)) pairLabel(context),
        DropdownButtonFormField<T>(
          initialValue: known ? value : null,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: SellerColors.title,
          ),
          borderRadius: BorderRadius.circular(14),
          dropdownColor: SellerColors.card,
          decoration: sellerInputDecoration(icon: icon),
          hint: Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: base.copyWith(color: SellerColors.muted, fontSize: 14.5),
          ),
          style: base.copyWith(fontSize: 15, color: SellerColors.title),
          validator: validator,
          menuMaxHeight: 360,
          items: [
            for (final (item, text) in options)
              if (item == null)
                DropdownMenuItem<T>(
                  enabled: false,
                  child: Text(
                    text.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: base.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: SellerColors.muted,
                    ),
                  ),
                )
              else
                DropdownMenuItem<T>(
                  value: item,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: indented.contains(item) ? 12 : 0,
                    ),
                    child: Text(text, overflow: TextOverflow.ellipsis),
                  ),
                ),
          ],
          onChanged: enabled
              ? (selected) {
                  if (selected != null) onChanged(selected);
                }
              : null,
        ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        text,
        style: const TextStyle(color: SellerColors.red, fontSize: 12.5),
      ),
    );
  }
}
