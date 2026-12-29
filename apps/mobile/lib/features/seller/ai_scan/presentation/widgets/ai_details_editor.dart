import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../listings/domain/seller_listing.dart';
import '../../../listings/presentation/screens/listing_editor_screen.dart'
    show listingPriceError, parsePriceCents, priceText;
import '../../../listings/presentation/widgets/listing_pickers.dart';
import '../../../listings/presentation/widgets/listing_widgets.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../domain/ai_part_details.dart';
import '../screens/photo_upload_screen.dart' show PartPhoto;
import 'ai_analysis_art.dart';
import 'ai_form_fields.dart';
import 'ai_results_widgets.dart';

/// Opens the camera and the quality check with [photos]; the new list, or
/// null when the seller backs out.
typedef EditPartPhotos = Future<List<PartPhoto>?> Function(
  List<PartPhoto> photos,
);

/// The detected details as fields, on the review itself; the vehicles have
/// their own page. What the analysis can't know may stay empty here: the
/// listing form asks for it.
class AiDetailsEditor extends StatefulWidget {
  const AiDetailsEditor({
    super.key,
    required this.details,
    required this.found,
    required this.photos,
    required this.onChanged,
    required this.onPhotosChanged,
    this.brandLogo,
    this.onEditPhotos,
  });

  /// What the fields start with, then follows them through [onChanged].
  final AiPartDetails details;

  /// What the AI found, to go back to.
  final AiPartDetails found;

  /// Of the brand in [details].
  final String? brandLogo;
  final List<PartPhoto> photos;
  final EditPartPhotos? onEditPhotos;

  /// After every change, checked or not.
  final ValueChanged<AiPartDetails> onChanged;
  final ValueChanged<List<PartPhoto>> onPhotosChanged;

  @override
  State<AiDetailsEditor> createState() => AiDetailsEditorState();
}

class AiDetailsEditorState extends State<AiDetailsEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: _details.partName);
  late final _brand = TextEditingController(text: _details.brand);
  late final _oem = TextEditingController(text: _details.oemNumber);
  late final _quantity = TextEditingController(text: '${_details.quantity}');
  late final _description = TextEditingController(text: _details.description);
  late final _storage = TextEditingController(text: _details.storageLocation);
  // Made on the first build: how a price is written depends on the language.
  late final _price = TextEditingController(
    text: switch (_details.priceCents) {
      final cents? => priceText(cents, _lang),
      null => '',
    },
  );

  late var _category = (
    id: _details.categoryId,
    slug: _details.categorySlug,
    name: _details.categoryName,
  );
  late var _condition = _details.condition;

  /// Never cuts a longer text that is already there.
  late final _descriptionMax = math.max(
    _descriptionLength,
    widget.details.description.length,
  );

  AiPartDetails get _details => widget.details;

  String get _lang => Localizations.localeOf(context).languageCode;

  /// Holds the changes back while several fields are set together.
  var _setting = false;
  var _listening = false;

  List<TextEditingController> get _controllers => [
    _name,
    _brand,
    _oem,
    _quantity,
    _description,
    _storage,
    _price,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listening) return;
    _listening = true;
    for (final controller in _controllers) {
      controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (_setting) return;
    final draft = _draft;
    // Moving the cursor is no change.
    if (!draft.sameAs(_details)) widget.onChanged(draft);
  }

  AiPartDetails get _draft => AiPartDetails(
    partName: _name.text.trim(),
    categoryName: _category.name,
    categorySlug: _category.slug,
    categoryId: _category.id,
    brand: _brand.text.trim(),
    oemNumber: _oem.text.trim(),
    condition: _condition,
    priceCents: parsePriceCents(_price.text),
    quantity: int.tryParse(_quantity.text.trim()) ?? _details.quantity,
    description: _description.text.trim(),
    storageLocation: _storage.text.trim(),
    suggestedVehicles: _details.suggestedVehicles,
    fitments: _details.fitments,
    packaging: _details.packaging,
  );

  /// Back to what the AI found. The price, stock, storage location and
  /// photos are the seller's own and stay.
  void reset() {
    final found = widget.found;
    _setting = true;
    setState(() {
      _name.text = found.partName;
      _brand.text = found.brand;
      _oem.text = found.oemNumber;
      _description.text = found.description;
      _category = (
        id: found.categoryId,
        slug: found.categorySlug,
        name: found.categoryName,
      );
      _condition = found.condition;
    });
    _setting = false;
    _changed();
    // Clears the errors of what was replaced.
    _form.currentState!.validate();
  }

  void _step(int by) {
    final now = int.tryParse(_quantity.text.trim()) ?? 1;
    _quantity.text = '${(now + by).clamp(1, maxListingQuantity)}';
  }

  /// Whether a reset would replace something the seller changed.
  bool get differsFromFound {
    final found = widget.found;
    return _details.partName != found.partName ||
        _details.brand != found.brand ||
        _details.oemNumber != found.oemNumber ||
        _details.description != found.description ||
        _details.categoryId != found.categoryId ||
        _details.categorySlug != found.categorySlug ||
        _details.condition != found.condition;
  }

  /// Whether every field is right; shows and scrolls to what is not.
  bool validate() {
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isEmpty) return true;
    Scrollable.ensureVisible(
      invalid.first.context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.3,
    );
    return false;
  }

  Future<void> _pickCategory() async {
    final picked = await pickListingCategory(context, selectedId: _category.id);
    if (picked == null || !mounted) return;
    _category = (id: picked.id, slug: picked.slug, name: picked.name(_lang));
    _changed();
  }

  Future<void> _editPhotos() async {
    final photos = await widget.onEditPhotos!(widget.photos);
    if (photos == null || photos.isEmpty || !mounted) return;
    widget.onPhotosChanged(photos);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? tooShort(String? value, int min) =>
        (value ?? '').trim().length < min ? l10n.listingTooShort(min) : null;

    final logo = widget.brandLogo;

    return Form(
      key: _form,
      // An error goes as soon as its field is right.
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          AiFieldRow(
            icon: Icons.sell_outlined,
            label: l10n.addPartNameLabel,
            child: AiTextField(
              controller: _name,
              maxLines: 2,
              hint: l10n.listingTitleHint,
              capitalization: TextCapitalization.sentences,
              validator: (value) => tooShort(value, minListingTitleLength),
            ),
          ),
          AiFieldRow(
            icon: Icons.apartment_rounded,
            label: l10n.listingBrandLabel,
            child: AiTextField(
              controller: _brand,
              hint: l10n.listingBrandHint,
              capitalization: TextCapitalization.words,
              prefix: logo != null
                  ? Image.asset(logo, height: 20, excludeFromSemantics: true)
                  : null,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.listingRequiredBrand
                  : null,
            ),
          ),
          AiFieldRow(
            icon: CupertinoIcons.barcode,
            label: l10n.aiResultsOem,
            child: AiTextField(
              controller: _oem,
              hint: l10n.listingOemHint,
              capitalization: TextCapitalization.characters,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? l10n.listingRequiredOem : null,
            ),
          ),
          AiFieldRow(
            icon: Icons.layers_outlined,
            label: l10n.listingCategoryLabel,
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: _pickCategory,
                borderRadius: BorderRadius.circular(9),
                child: InputDecorator(
                  decoration: aiFieldDecoration(suffix: _arrow),
                  child: Text(_category.name, style: aiValueStyle),
                ),
              ),
            ),
          ),
          AiFieldRow(
            icon: Icons.verified_user_outlined,
            label: l10n.listingConditionLabel,
            child: _conditionField(l10n),
          ),
          AiFieldRow(
            icon: Icons.inventory_2_outlined,
            label: l10n.listingQuantityLabel,
            child: _quantityField(l10n),
          ),
          AiFieldRow(
            icon: Icons.location_on_outlined,
            label: l10n.aiResultsStorage,
            optional: true,
            child: AiTextField(
              controller: _storage,
              hint: l10n.listingStorageHint,
              capitalization: TextCapitalization.sentences,
              validator: (value) =>
                  (value ?? '').trim().length > maxListingStorageLength
                  ? l10n.listingStorageTooLong(maxListingStorageLength)
                  : null,
            ),
          ),
          AiFieldRow(
            icon: Icons.description_outlined,
            label: l10n.listingDescriptionLabel,
            child: TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 8,
              maxLength: _descriptionMax,
              textCapitalization: TextCapitalization.sentences,
              style: aiValueStyle.copyWith(height: 1.3),
              decoration: aiFieldDecoration(hint: l10n.listingDescriptionHint),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? null
                  : tooShort(value, minListingDescriptionLength),
            ),
          ),
          AiFieldRow(
            icon: Icons.euro_rounded,
            label: l10n.aiResultsPrice,
            child: AiTextField(
              controller: _price,
              hint: priceText(4990, _lang),
              keyboard: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? null
                  : listingPriceError(l10n, value),
            ),
          ),
          AiFieldRow(
            icon: Icons.image_outlined,
            label: l10n.addPartImagesSection,
            child: _images(l10n),
          ),
        ],
      ),
    );
  }

  /// Short, as buyers read it on a phone; the listing form takes more.
  static const _descriptionLength = 200;

  static const _arrow = Icon(
    Icons.keyboard_arrow_down_rounded,
    color: AiColors.navy,
  );

  Widget _conditionField(AppLocalizations l10n) {
    // The theme's font: a bare style falls back to the platform's.
    final style = (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
        .merge(aiValueStyle);
    return DropdownButtonFormField<ListingCondition>(
      // Built again when a reset changes the value.
      key: ValueKey(_condition),
      initialValue: _condition,
      isExpanded: true,
      isDense: true,
      icon: _arrow,
      borderRadius: BorderRadius.circular(12),
      dropdownColor: Colors.white,
      hint: Text(l10n.addPartChoose, style: aiValueStyle),
      style: style,
      decoration: aiFieldDecoration(),
      items: [
        for (final condition in ListingCondition.values)
          DropdownMenuItem(
            value: condition,
            child: Text(listingConditionLabel(l10n, condition)),
          ),
      ],
      onChanged: (value) {
        _condition = value;
        _changed();
      },
    );
  }

  Widget _quantityField(AppLocalizations l10n) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 190),
      child: SellerQuantityRow(
        fieldKey: const ValueKey('ai-quantity'),
        controller: _quantity,
        onStep: _step,
        size: 44,
        gap: 4,
        radius: 9,
        style: aiValueStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
        decoration: aiFieldDecoration(),
        buttonColor: AiColors.lavender,
        iconColor: AiColors.violet,
        validator: (value) => listingQuantityError(l10n, value),
      ),
    ),
  );

  Widget _images(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AiPhotoStrip(widget.photos, size: 64),
      if (widget.onEditPhotos != null) ...[
        const SizedBox(height: 10),
        _button(Icons.add_a_photo_outlined, l10n.listingPhotoEdit, _editPhotos),
      ],
    ],
  );

  Widget _button(IconData icon, String label, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: SellerColors.purple,
          side: const BorderSide(color: SellerColors.purple),
        ),
      );
}
