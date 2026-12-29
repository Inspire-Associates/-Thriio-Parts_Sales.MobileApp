import 'dart:convert' show jsonEncode;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/forms/field_pair.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../ai_scan/domain/part_packaging.dart';
import '../../../dashboard/presentation/providers/seller_dashboard_providers.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../domain/listing_catalogue.dart';
import '../../domain/seller_listing.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_pickers.dart';
import '../widgets/listing_widgets.dart';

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

/// A listing: a draft to fill in and publish, or where a listing stands.
class ListingEditorScreen extends ConsumerWidget {
  const ListingEditorScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = ref.watch(sellerListingProvider(id));
    return listing.when(
      skipLoadingOnReload: true,
      loading: () => const SellerLoading(),
      error: (error, _) => SellerLoadError(
        error: error,
        onRetry: () => ref.invalidate(sellerListingProvider(id)),
      ),
      data: (listing) => _Editor(key: ValueKey(listing.id), initial: listing),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({super.key, required this.initial});

  final SellerListing initial;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final _form = GlobalKey<FormState>();
  late SellerListing _listing = widget.initial;

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  final _brand = TextEditingController();
  final _oem = TextEditingController();
  final _storage = TextEditingController();
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _handlingNotes = TextEditingController();
  Set<PackingOption> _packing = const {};
  String? _categoryId;
  ListingCondition? _condition;
  List<ListingFitment> _fitments = const [];

  /// Saving, publishing, or another change on its way.
  var _busy = false;
  var _uploading = 0;

  /// After a refused publish: point at what is missing.
  var _showMissing = false;

  /// Publishing checks every field; saving a draft only what is typed.
  var _strict = false;

  @override
  void initState() {
    super.initState();
    _fill(_listing);
    for (final controller in _controllers) {
      controller.addListener(_changed);
    }
  }

  List<TextEditingController> get _controllers => [
    _title,
    _description,
    _price,
    _quantity,
    _brand,
    _oem,
    _storage,
    _length,
    _width,
    _height,
    _weight,
    _handlingNotes,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The price follows the language's decimal mark until it is edited.
    if (!_priceEdited && _listing.priceCents != null) {
      _price.text = priceText(_listing.priceCents!, _lang);
    }
    if (!_sizesFilled) _fillSizes(_listing.packaging);
  }

  var _priceEdited = false;
  var _sizesFilled = false;

  /// "56", "28,5": without zeros that say nothing.
  void _fillSizes(PartPackaging packaging) {
    _sizesFilled = true;
    String text(double? value) {
      if (value == null) return '';
      final text = value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
      return _lang == 'fr' ? text.replaceAll('.', ',') : text;
    }

    _length.text = text(packaging.lengthCm);
    _width.text = text(packaging.widthCm);
    _height.text = text(packaging.heightCm);
    _weight.text = text(packaging.weightKg);
  }

  PartPackaging get _packaging => PartPackaging(
    lengthCm: parseMeasure(_length.text),
    widthCm: parseMeasure(_width.text),
    heightCm: parseMeasure(_height.text),
    weightKg: parseMeasure(_weight.text),
    options: _packing,
    notes: _handlingNotes.text.trim(),
  );

  String get _lang => Localizations.localeOf(context).languageCode;

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The fields from [listing], as the server has it.
  void _fill(SellerListing listing) {
    _title.text = listing.title;
    _description.text = listing.description;
    _quantity.text = '${listing.quantity}';
    _brand.text = listing.brand ?? '';
    _oem.text = listing.oemNumber ?? '';
    _storage.text = listing.storageLocation ?? '';
    _categoryId = listing.categoryId;
    _condition = listing.condition;
    _fitments = listing.fitments;
    _packing = listing.packaging.options;
    _handlingNotes.text = listing.packaging.notes;
    // The first time once the language is known, for the decimal mark.
    if (_sizesFilled) _fillSizes(listing.packaging);
  }

  int? get _priceCents => parsePriceCents(_price.text);

  /// What differs from the saved listing.
  ListingChanges get _changes {
    final listing = _listing;
    final title = _title.text.trim();
    final description = _description.text.trim();
    final price = _priceCents;
    final quantity = int.tryParse(_quantity.text.trim());
    final brand = _brand.text.trim();
    final oem = _oem.text.trim();
    final storage = _storage.text.trim();
    final fitmentIds = [for (final fitment in _fitments) fitment.modelId];
    final savedIds = [for (final fitment in listing.fitments) fitment.modelId];

    final packaging = _packaging;

    return ListingChanges(
      title: title != listing.title && title.isNotEmpty ? title : null,
      description: description != listing.description ? description : null,
      categoryId: _categoryId != listing.categoryId ? _categoryId : null,
      priceCents: price != null && price != listing.priceCents ? price : null,
      condition: _condition != listing.condition ? _condition : null,
      quantity:
          quantity != null && quantity >= 1 && quantity != listing.quantity
          ? quantity
          : null,
      brand: brand != (listing.brand ?? '') ? brand : null,
      oemNumber: oem != (listing.oemNumber ?? '') ? oem : null,
      storageLocation: storage != (listing.storageLocation ?? '')
          ? storage
          : null,
      packaging:
          jsonEncode(packaging.toJson()) !=
              jsonEncode(listing.packaging.toJson())
          ? packaging
          : null,
      fitments: fitmentIds.join(',') != savedIds.join(',') ? _fitments : null,
    );
  }

  bool get _dirty => _listing.isDraft && !_changes.isEmpty;

  Set<ListingField> get _missing => missingForPublish(
    title: _title.text,
    description: _description.text,
    categoryId: _categoryId,
    priceCents: _priceCents,
    condition: _condition,
    brand: _brand.text,
    oemNumber: _oem.text,
    fitmentCount: _fitments.length,
    photoCount: _listing.photos.length,
  );

  /// The lists and the dashboard show the change too.
  void _refreshOthers() {
    ref.invalidate(sellerListingsProvider);
    ref.invalidate(sellerDashboardProvider);
  }

  void _show(String message) {
    if (mounted) showAuthSnackBar(context, message);
  }

  Future<T?> _run<T>(Future<T> Function() action) async {
    if (_busy) return null;
    setState(() => _busy = true);
    ListingFailure? failure;
    try {
      return await action();
    } on ListingFailure catch (error) {
      failure = error;
      return null;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (failure != null) _explain(failure);
      }
    }
  }

  void _explain(ListingFailure failure) {
    if (failure.reason == ListingFailureReason.notVerified) {
      _explainVerification();
      return;
    }
    if (failure.reason == ListingFailureReason.incomplete) {
      setState(() => _showMissing = true);
    }
    _show(listingFailureMessage(AppLocalizations.of(context), failure));
  }

  /// Sends what changed; true when there was nothing to send or it went.
  Future<bool> _save({bool quiet = false}) async {
    _strict = false;
    if (!(_form.currentState?.validate() ?? true)) return false;
    final changes = _changes;
    if (changes.isEmpty) return true;

    final saved = await _run(
      () => ref
          .read(sellerListingsRepositoryProvider)
          .update(_listing.id, changes),
    );
    if (saved == null || !mounted) return false;
    setState(() => _listing = saved);
    _refreshOthers();
    if (!quiet) _show(AppLocalizations.of(context).listingSaved);
    return true;
  }

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context);
    _strict = true;
    final fieldsOk = _form.currentState?.validate() ?? true;
    if (!fieldsOk || _missing.isNotEmpty) {
      setState(() => _showMissing = true);
      _show(l10n.listingErrorIncomplete);
      return;
    }
    if (!await _save(quiet: true)) return;

    final published = await _run(
      () => ref.read(sellerListingsRepositoryProvider).publish(_listing.id),
    );
    if (published == null || !mounted) return;
    setState(() => _listing = published);
    _refreshOthers();
    _show(l10n.listingPublished);
  }

  Future<void> _unpublish() async {
    final draft = await _run(
      () => ref.read(sellerListingsRepositoryProvider).unpublish(_listing.id),
    );
    if (draft == null || !mounted) return;
    setState(() {
      _listing = draft;
      _fill(draft);
    });
    _refreshOthers();
    _show(AppLocalizations.of(context).listingUnpublished);
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.listingArchiveConfirmTitle),
        content: Text(l10n.listingArchiveConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: SellerColors.red),
            child: Text(l10n.listingArchive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final archived = await _run(
      () => ref.read(sellerListingsRepositoryProvider).archive(_listing.id),
    );
    if (archived == null || !mounted) return;
    setState(() {
      _listing = archived;
      _fill(archived);
    });
    _refreshOthers();
    _show(l10n.listingArchived);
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

  // ---- photos

  Future<void> _addPhotos() async {
    final l10n = AppLocalizations.of(context);
    final room = maxListingPhotos - _listing.photos.length;
    if (room <= 0) {
      _show(l10n.listingErrorTooManyPhotos(maxListingPhotos));
      return;
    }
    final source = await askListingPhotoSource(context);
    if (source == null || !mounted) return;

    final List<PickedListingPhoto> picked;
    try {
      picked = await ref
          .read(listingPhotoPickerProvider)
          .pick(source: source, limit: room);
    } on PlatformException {
      _show(l10n.photoNoAccess);
      return;
    } on ListingFailure catch (failure) {
      _show(listingFailureMessage(l10n, failure));
      return;
    }
    if (picked.isEmpty || !mounted) return;

    setState(() => _uploading = picked.length);
    final repository = ref.read(sellerListingsRepositoryProvider);
    try {
      for (final photo in picked) {
        final updated = await repository.addPhoto(
          _listing.id,
          photo.bytes,
          filename: photo.filename,
        );
        if (!mounted) return;
        setState(() {
          _listing = updated;
          _uploading--;
        });
      }
      _refreshOthers();
    } on ListingFailure catch (failure) {
      _show(listingFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _uploading = 0);
    }
  }

  Future<void> _removePhoto(ListingPhoto photo) async {
    final updated = await _run(
      () => ref
          .read(sellerListingsRepositoryProvider)
          .removePhoto(_listing.id, photo.id),
    );
    if (updated == null || !mounted) return;
    setState(() => _listing = updated);
    _refreshOthers();
  }

  // ---- leaving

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
    final editable = _listing.isDraft && !_busy;
    final missing = _showMissing ? _missing : const <ListingField>{};

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmLeave() && mounted) _leave();
      },
      child: Form(
        key: _form,
        // An error goes as soon as its field is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: SellerScaffold(
          onBack: () async {
            if (await _confirmLeave() && mounted) _leave();
          },
          children: [
            _Heading(listing: _listing),
            if (!_listing.isDraft)
              _StatusBanner(
                status: _listing.status,
                busy: _busy,
                onUnpublish: _unpublish,
                onArchive: _archive,
              ),
            _PhotosCard(
              photos: _listing.photos,
              uploading: _uploading,
              editable: editable && _uploading == 0,
              error: missing.contains(ListingField.photos)
                  ? l10n.listingRequiredPhoto
                  : null,
              onAdd: _addPhotos,
              onRemove: _removePhoto,
            ),
            _partCard(l10n, editable, missing),
            _vehiclesCard(l10n, editable, missing),
            _priceCard(l10n, editable),
            _packagingCard(l10n, editable),
            if (_listing.isDraft) ...[
              const SizedBox(height: 4),
              SellerPrimaryButton(
                text: l10n.listingPublish,
                leadingIcon: Icons.storefront_rounded,
                isLoading: _busy,
                onPressed: _uploading > 0 ? null : _publish,
              ),
              const SizedBox(height: 12),
              SellerOutlineButton(
                text: l10n.listingSaveDraft,
                onPressed: _busy || !_dirty ? null : _save,
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton.icon(
                  onPressed: _busy ? null : _archive,
                  style: TextButton.styleFrom(
                    foregroundColor: SellerColors.red,
                  ),
                  icon: const Icon(Icons.inventory_2_outlined, size: 20),
                  label: Text(l10n.listingArchive),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _required(bool missing, String message) =>
      _strict && missing ? message : null;

  Widget _partCard(
    AppLocalizations l10n,
    bool editable,
    Set<ListingField> missing,
  ) {
    final categories = ref.watch(listingCategoriesProvider).value ?? const [];
    CatalogueCategory? category;
    for (final item in categories) {
      if (item.id == _categoryId) category = item;
    }

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.settings_suggest_outlined,
            title: l10n.listingDetailsSection,
          ),
          SellerTextField(
            label: l10n.listingTitleLabel,
            hint: l10n.listingTitleHint,
            icon: Icons.title_rounded,
            controller: _title,
            required: true,
            enabled: editable,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty ||
                  (_strict && text.length < minListingTitleLength)) {
                return l10n.listingTooShort(minListingTitleLength);
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          SellerFieldLabel(l10n.listingCategoryLabel, required: true),
          _PickerField(
            icon: Icons.category_outlined,
            text:
                category?.name(_lang) ??
                (_categoryId == null ? null : l10n.listingCategoryChosen),
            hint: l10n.listingCategoryPick,
            enabled: editable,
            error: missing.contains(ListingField.category)
                ? l10n.listingRequiredCategory
                : null,
            onTap: () async {
              final picked = await pickListingCategory(
                context,
                selectedId: _categoryId,
              );
              if (picked != null) setState(() => _categoryId = picked.id);
            },
          ),
          const SizedBox(height: 14),
          SellerFieldLabel(l10n.listingConditionLabel, required: true),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final condition in ListingCondition.values)
                ChoiceChip(
                  label: Text(listingConditionLabel(l10n, condition)),
                  selected: _condition == condition,
                  onSelected: editable
                      ? (_) => setState(() => _condition = condition)
                      : null,
                  selectedColor: SellerColors.purpleSoft,
                  side: BorderSide(
                    color: _condition == condition
                        ? SellerColors.purple
                        : SellerColors.fieldBorder,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _condition == condition
                        ? SellerColors.purple
                        : SellerColors.title,
                  ),
                ),
            ],
          ),
          if (missing.contains(ListingField.condition))
            _ErrorText(l10n.listingRequiredCondition),
          const SizedBox(height: 14),
          SellerTextField(
            label: l10n.listingBrandLabel,
            hint: l10n.listingBrandHint,
            icon: Icons.local_offer_outlined,
            controller: _brand,
            required: true,
            enabled: editable,
            textCapitalization: TextCapitalization.words,
            validator: (value) => _required(
              (value ?? '').trim().isEmpty,
              l10n.listingRequiredBrand,
            ),
          ),
          const SizedBox(height: 14),
          SellerTextField(
            label: l10n.listingOemLabel,
            hint: l10n.listingOemHint,
            icon: Icons.tag_rounded,
            controller: _oem,
            required: true,
            enabled: editable,
            textCapitalization: TextCapitalization.characters,
            validator: (value) => _required(
              (value ?? '').trim().isEmpty,
              l10n.listingRequiredOem,
            ),
          ),
          const SizedBox(height: 14),
          SellerFieldLabel(l10n.listingDescriptionLabel, required: true),
          TextFormField(
            controller: _description,
            enabled: editable,
            minLines: 4,
            maxLines: 10,
            maxLength: maxListingDescriptionLength,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 15, color: SellerColors.title),
            decoration: sellerInputDecoration(
              icon: Icons.notes_rounded,
              hint: l10n.listingDescriptionHint,
            ).copyWith(counterText: ''),
            validator: (value) => _required(
              (value ?? '').trim().length < minListingDescriptionLength,
              l10n.listingTooShort(minListingDescriptionLength),
            ),
          ),
          const SizedBox(height: 14),
          // Optional: where the seller keeps the part, for their own use.
          SellerTextField(
            label: l10n.listingStorageLabel,
            hint: l10n.listingStorageHint,
            icon: Icons.warehouse_outlined,
            controller: _storage,
            enabled: editable,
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

  Widget _vehiclesCard(
    AppLocalizations l10n,
    bool editable,
    Set<ListingField> missing,
  ) {
    return SellerCard(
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
                    onDeleted: editable
                        ? () => setState(
                            () => _fitments = [
                              for (final other in _fitments)
                                if (other != fitment) other,
                            ],
                          )
                        : null,
                    deleteButtonTooltipMessage: l10n.listingFitmentRemove(
                      fitment.label,
                    ),
                  ),
              ],
            ),
          if (missing.contains(ListingField.fitment))
            _ErrorText(l10n.listingRequiredFitment),
          if (editable) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final picked = await pickListingVehicles(
                    context,
                    selected: _fitments,
                  );
                  if (picked != null) setState(() => _fitments = picked);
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
        ],
      ),
    );
  }

  /// All of it is optional, as when the part was added.
  Widget _packagingCard(AppLocalizations l10n, bool editable) {
    Widget field(
      String label,
      String unit,
      IconData icon,
      TextEditingController controller,
      double max,
    ) => SellerTextField(
      label: '$label ($unit)',
      hint: '0',
      icon: icon,
      controller: controller,
      enabled: editable,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        final text = (value ?? '').trim();
        if (text.isEmpty) return null;
        final number = parseMeasure(text);
        if (number == null) return l10n.packagingInvalid;
        return number > max ? l10n.packagingTooLarge : null;
      },
    );
    Widget size(
      String label,
      IconData icon,
      TextEditingController controller,
    ) => field(label, l10n.packagingCm, icon, controller, maxPackageSideCm);

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.inventory_2_outlined,
            title: l10n.packagingTitle,
            subtitle: l10n.packagingBody,
          ),
          FieldPair(
            left: size(l10n.packagingLength, Icons.straighten_rounded, _length),
            right: size(l10n.packagingWidth, Icons.swap_horiz_rounded, _width),
          ),
          const SizedBox(height: 14),
          FieldPair(
            left: size(l10n.packagingHeight, Icons.height_rounded, _height),
            right: field(
              l10n.packagingWeight,
              l10n.packagingKg,
              Icons.scale_outlined,
              _weight,
              maxPackageWeightKg,
            ),
          ),
          const SizedBox(height: 14),
          SellerFieldLabel(l10n.packagingHandling),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (option, label) in [
                (PackingOption.standard, l10n.packagingStandard),
                (PackingOption.fragile, l10n.packagingFragile),
                (PackingOption.water, l10n.packagingWater),
              ])
                FilterChip(
                  label: Text(label),
                  selected: _packing.contains(option),
                  onSelected: editable
                      ? (selected) => setState(
                          () => _packing = selected
                              ? {..._packing, option}
                              : _packing.difference({option}),
                        )
                      : null,
                  selectedColor: SellerColors.purpleSoft,
                  checkmarkColor: SellerColors.purple,
                  side: BorderSide(
                    color: _packing.contains(option)
                        ? SellerColors.purple
                        : SellerColors.fieldBorder,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _packing.contains(option)
                        ? SellerColors.purple
                        : SellerColors.title,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SellerFieldLabel(l10n.packagingNotes),
          TextFormField(
            controller: _handlingNotes,
            enabled: editable,
            minLines: 2,
            maxLines: 5,
            maxLength: maxPackagingNotes,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 15, color: SellerColors.title),
            decoration: sellerInputDecoration(
              icon: Icons.notes_rounded,
              hint: l10n.packagingNotesHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceCard(AppLocalizations l10n, bool editable) {
    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.euro_rounded,
            title: l10n.addPartPricingSection,
          ),
          FieldPair(
            left: SellerTextField(
              label: l10n.listingPriceLabel,
              hint: priceText(4990, _lang),
              icon: Icons.sell_outlined,
              controller: _price,
              required: true,
              enabled: editable,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => _priceEdited = true,
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) {
                  return _required(true, l10n.listingPriceInvalid);
                }
                final cents = parsePriceCents(text);
                if (cents == null || cents <= 0) {
                  return l10n.listingPriceInvalid;
                }
                if (cents > maxListingPriceCents) {
                  return l10n.listingPriceTooHigh;
                }
                return null;
              },
            ),
            right: SellerTextField(
              key: const ValueKey('listing-quantity'),
              label: l10n.listingQuantityLabel,
              hint: '1',
              icon: Icons.inventory_2_outlined,
              controller: _quantity,
              required: true,
              // Held or sold units are not in it; it only changes on a draft.
              enabled: editable,
              keyboardType: TextInputType.number,
              validator: (value) =>
                  editable ? listingQuantityError(l10n, value) : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.listing});

  final SellerListing listing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
      child: Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(
              listing.isDraft ? l10n.listingEditTitle : l10n.listingViewTitle,
              style: AppTypography.pageHeading.copyWith(
                color: SellerColors.title,
                fontSize: 24,
              ),
            ),
          ),
          ListingStatusPill(status: listing.status),
        ],
      ),
    );
  }
}

/// Why a listing that isn't a draft can't be changed, and what to do.
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.status,
    required this.busy,
    required this.onUnpublish,
    required this.onArchive,
  });

  final ListingStatus status;
  final bool busy;
  final VoidCallback onUnpublish;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (text, color, background) = switch (status) {
      ListingStatus.published => (
        l10n.listingBannerPublished,
        SellerColors.green,
        SellerColors.greenSoft,
      ),
      ListingStatus.reserved => (
        l10n.listingBannerReserved,
        SellerColors.amber,
        SellerColors.amberSoft,
      ),
      ListingStatus.sold => (
        l10n.listingBannerSold,
        AppColors.darkTeal,
        AppColors.mint,
      ),
      _ => (
        l10n.listingBannerArchived,
        SellerColors.muted,
        SellerColors.purpleSoft,
      ),
    };

    return SellerCard(
      color: background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.35,
                    color: SellerColors.title,
                  ),
                ),
              ),
            ],
          ),
          if (status == ListingStatus.published) ...[
            const SizedBox(height: 14),
            SellerPrimaryButton(
              text: l10n.listingUnpublish,
              leadingIcon: Icons.edit_outlined,
              isLoading: busy,
              onPressed: onUnpublish,
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton.icon(
                onPressed: busy ? null : onArchive,
                style: TextButton.styleFrom(foregroundColor: SellerColors.red),
                icon: const Icon(Icons.inventory_2_outlined, size: 20),
                label: Text(l10n.listingArchive),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotosCard extends StatelessWidget {
  const _PhotosCard({
    required this.photos,
    required this.uploading,
    required this.editable,
    required this.error,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ListingPhoto> photos;
  final int uploading;
  final bool editable;
  final String? error;
  final VoidCallback onAdd;
  final ValueChanged<ListingPhoto> onRemove;

  static const double _tile = 96;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canAdd = editable && photos.length + uploading < maxListingPhotos;

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.photo_library_outlined,
            title: l10n.listingPhotosSection,
            subtitle: l10n.listingPhotosHint(maxListingPhotos),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (index, photo) in photos.indexed)
                SizedBox(
                  width: _tile,
                  height: _tile,
                  child: Stack(
                    children: [
                      ListingPicture(photo: photo, size: _tile, radius: 14),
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
                      if (editable)
                        PositionedDirectional(
                          top: 2,
                          end: 2,
                          child: IconButton.filled(
                            tooltip: l10n.listingPhotoRemove,
                            onPressed: () => onRemove(photo),
                            iconSize: 16,
                            visualDensity: VisualDensity.compact,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                    ],
                  ),
                ),
              for (var i = 0; i < uploading; i++)
                Container(
                  width: _tile,
                  height: _tile,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: SellerColors.purpleSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const CircularProgressIndicator(
                    color: SellerColors.purple,
                  ),
                ),
              if (canAdd)
                Semantics(
                  button: true,
                  label: l10n.listingPhotoAdd,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: onAdd,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: _tile,
                      height: _tile,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: error == null
                              ? SellerColors.purple
                              : SellerColors.red,
                          width: 1.4,
                        ),
                        color: SellerColors.card,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo_outlined,
                            color: SellerColors.purple,
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              l10n.listingPhotoAdd,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: SellerColors.purple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (error != null) _ErrorText(error!),
        ],
      ),
    );
  }
}

/// Looks like a field; opens a picker.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.text,
    required this.hint,
    required this.enabled,
    required this.onTap,
    this.error,
  });

  final IconData icon;
  final String? text;
  final String hint;
  final bool enabled;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        isEmpty: text == null,
        decoration: sellerInputDecoration(icon: icon, hint: hint).copyWith(
          errorText: error,
          enabled: enabled,
          suffixIcon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: SellerColors.title,
          ),
        ),
        child: Text(
          text ?? '',
          style: const TextStyle(fontSize: 15, color: SellerColors.title),
        ),
      ),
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
