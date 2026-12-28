import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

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
import '../../domain/listing_catalogue.dart';
import '../../domain/seller_listing.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_pickers.dart';
import '../widgets/listing_widgets.dart';
import 'listing_editor_screen.dart';
import 'part_photo_review_screen.dart' show PhotoReviewRequest;

/// What the AI flow already knows about the part.
class NewListingPrefill {
  const NewListingPrefill({
    required this.photos,
    required this.details,
    this.vehicles = const [],
  });

  final List<XFile> photos;
  final AiPartDetails details;

  /// The compatible vehicles the seller ticked.
  final List<CompatibleVehicle> vehicles;
}

/// "Add new part": the whole listing on one page. The button creates the
/// draft, sends the photos and publishes it. When publishing is refused
/// (seller not verified yet, say) the draft is kept and opened instead.
///
/// Opened from Listings it is empty, and the photos only get the quality
/// check. After the AI analysis it starts with a [prefill].
class NewListingScreen extends ConsumerStatefulWidget {
  const NewListingScreen({super.key, this.prefill});

  final NewListingPrefill? prefill;

  @override
  ConsumerState<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends ConsumerState<NewListingScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _oem = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _description = TextEditingController();
  final _storage = TextEditingController();
  final _pricingKey = GlobalKey();

  String? _categoryId;
  ListingCondition? _condition;
  List<ListingFitment> _fitments = const [];

  /// Ticked in the AI flow, but not found in the catalogue.
  List<CompatibleVehicle> _unmatched = const [];
  final List<PickedListingPhoto> _photos = [];

  var _busy = false;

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

    unawaited(_fillPhotos(prefill.photos));
    unawaited(_fillVehicles(prefill.vehicles));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Not before: how a price is written depends on the language.
      if (details.priceCents case final cents?) {
        _price.text = priceText(cents, _lang);
      }
      // The first thing the analysis can't know.
      final target = _pricingKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 400),
          alignment: 0.3,
        );
      }
    });
  }

  Future<void> _fillPhotos(List<XFile> files) async {
    final photos = await _pickedFrom(files.take(maxListingPhotos), const {});
    if (mounted) setState(() => _photos.addAll(photos));
  }

  /// The analysis names vehicles; the listing needs the catalogue's own. The
  /// ones without a match are shown for the seller to add.
  Future<void> _fillVehicles(List<CompatibleVehicle> vehicles) async {
    if (vehicles.isEmpty) return;
    final found = <ListingFitment>[];
    final unmatched = <CompatibleVehicle>[];
    try {
      final catalogue = ref.read(listingCatalogueRepositoryProvider);
      final makes = await catalogue.makes();
      final models = <String, List<VehicleModelOption>>{};
      for (final vehicle in vehicles) {
        final make = makes
            .where((m) => m.name.toLowerCase() == vehicle.make.toLowerCase())
            .firstOrNull;
        final model = make == null
            ? null
            : closestModel(
                models[make.id] ??= await catalogue.models(make.id),
                name: vehicle.model,
                yearFrom: vehicle.yearFrom,
                yearTo: vehicle.yearTo,
              );
        if (make == null || model == null) {
          unmatched.add(vehicle);
        } else {
          found.add(ListingFitment.of(make, model));
        }
      }
    } on ListingFailure {
      found.clear();
      unmatched
        ..clear()
        ..addAll(vehicles);
    }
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
          _photos.isNotEmpty);

  void _show(String message) {
    if (mounted) showAuthSnackBar(context, message);
  }

  // ---- photos

  /// Photos go through the capture screen, then the Photo Upload screen:
  /// its Next Step checks them and shows any that need an update. Only the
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
    final taken = await context.push<List<XFile>>(
      AppRoutes.sellerCapturePhotos,
      extra: current,
    );
    if (taken == null || !mounted) return;

    final files = taken.take(maxListingPhotos).toList();
    for (final file in files) {
      names.putIfAbsent(file, () => file.name);
    }
    final reviewed = await context.push<List<PartPhoto>>(
      AppRoutes.sellerPhotoUpload,
      extra: PhotoReviewRequest.captured(files),
    );
    if (reviewed == null || !mounted) return;

    final kept = await _pickedFrom([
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

  /// The files as the listing sends them. [names] keeps the filenames of the
  /// photos that came from the listing; a file over the API limit is left out.
  Future<List<PickedListingPhoto>> _pickedFrom(
    Iterable<XFile> files,
    Map<XFile, String> names,
  ) async {
    final picked = <PickedListingPhoto>[];
    for (final file in files) {
      final bytes = await file.readAsBytes();
      if (bytes.length > maxListingPhotoBytes) continue;
      picked.add(
        PickedListingPhoto(
          bytes: bytes,
          filename: names[file] ?? (file.name.isEmpty ? 'part.jpg' : file.name),
        ),
      );
    }
    return picked;
  }

  // ---- sending

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _tried = true);
    final fieldsOk = _form.currentState?.validate() ?? false;
    if (!fieldsOk || _photos.isEmpty || _fitments.isEmpty) {
      _show(l10n.listingErrorIncomplete);
      return;
    }

    setState(() => _busy = true);
    final repository = ref.read(sellerListingsRepositoryProvider);
    SellerListing listing;
    try {
      listing = await repository.create(_name.text.trim());
    } on ListingFailure catch (failure) {
      _show(listingFailureMessage(l10n, failure));
      if (mounted) setState(() => _busy = false);
      return;
    }

    // The draft exists now: whatever happens next, it is kept.
    ListingFailure? problem;
    try {
      final brand = _brand.text.trim();
      final oem = _oem.text.trim();
      listing = await repository.update(
        listing.id,
        ListingChanges(
          description: _description.text.trim(),
          categoryId: _categoryId,
          priceCents: parsePriceCents(_price.text),
          condition: _condition,
          brand: brand,
          oemNumber: oem,
          quantity: int.parse(_quantity.text.trim()),
          storageLocation: _storage.text.trim(),
          fitments: _fitments,
        ),
      );
      for (final photo in _photos) {
        listing = await repository.addPhoto(
          listing.id,
          photo.bytes,
          filename: photo.filename,
        );
      }
      listing = await repository.publish(listing.id);
    } on ListingFailure catch (failure) {
      problem = failure;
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
          ? l10n.listingPublished
          : l10n.addPartSavedAsDraft(listingFailureMessage(l10n, problem)),
    );
    // Back from the listing goes to where "Add part" was tapped.
    context.pushReplacement(AppRoutes.sellerListing(listing.id));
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

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmLeave() && mounted) _leave();
      },
      child: Form(
        key: _form,
        child: SellerScaffold(
          onBack: () async {
            if (await _confirmLeave() && mounted) _leave();
          },
          bottomBar: SellerPrimaryButton(
            text: l10n.addPartSubmit,
            leadingIcon: Icons.cloud_upload_outlined,
            isLoading: _busy,
            onPressed: _submit,
          ),
          children: [
            SellerPageHeader(
              icon: Icons.inventory_2_outlined,
              title: l10n.addPartTitle,
              subtitle: l10n.addPartBody,
              image: SellerAssets.addPartHero,
            ),
            _infoCard(l10n),
            _pricingCard(l10n),
            _detailsCard(l10n),
            _vehiclesCard(l10n),
            _photosCard(l10n),
          ],
        ),
      ),
    );
  }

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
            validator: (value) =>
                value == null ? l10n.listingRequiredCategory : null,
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
          SellerFieldRow(
            left: SellerTextField(
              label: l10n.listingBrandLabel,
              hint: l10n.listingBrandHint,
              icon: Icons.local_offer_outlined,
              controller: _brand,
              required: true,
              enabled: !_busy,
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.listingRequiredBrand
                  : null,
            ),
            right: SellerTextField(
              label: l10n.listingOemLabel,
              hint: l10n.listingOemHint,
              icon: Icons.tag_rounded,
              controller: _oem,
              required: true,
              enabled: !_busy,
              textCapitalization: TextCapitalization.characters,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? l10n.listingRequiredOem : null,
            ),
          ),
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
            validator: (value) =>
                value == null ? l10n.listingRequiredCondition : null,
            onChanged: (value) => setState(() => _condition = value),
          ),
        ],
      ),
    );
  }

  Widget _vehiclesCard(AppLocalizations l10n) {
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
          FieldPair(
            left: SellerTextField(
              label: l10n.listingPriceLabel,
              hint: priceText(4990, _lang),
              icon: Icons.euro_rounded,
              controller: _price,
              required: true,
              enabled: !_busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) => listingPriceError(l10n, value),
            ),
            right: SellerTextField(
              key: const ValueKey('listing-quantity'),
              label: l10n.listingQuantityLabel,
              hint: '1',
              icon: Icons.inventory_2_outlined,
              controller: _quantity,
              required: true,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              validator: (value) => listingQuantityError(l10n, value),
            ),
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
                (value ?? '').trim().length < minListingDescriptionLength
                ? l10n.listingTooShort(minListingDescriptionLength)
                : null,
          ),
          const SizedBox(height: 14),
          // Optional: for a big stock, the place the seller finds it.
          SellerTextField(
            label: l10n.listingStorageLabel,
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

  static const double _tile = 96;

  Widget _photosCard(AppLocalizations l10n) {
    final missing = _tried && _photos.isEmpty;
    // Always open: the capture screen shows, changes and adds the photos.
    final label = _photos.isEmpty
        ? l10n.listingPhotoAdd
        : l10n.listingPhotoEdit;

    return SellerCard(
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
