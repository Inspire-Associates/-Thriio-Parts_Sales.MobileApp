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

/// The detected details as fields, on the results screen itself. What the
/// analysis can't know may stay empty here: the listing form asks for it.
class AiDetailsEditor extends StatefulWidget {
  const AiDetailsEditor({
    super.key,
    required this.details,
    required this.found,
    required this.photos,
    this.brandLogo,
    this.onEditPhotos,
  });

  final AiPartDetails details;

  /// What the AI found, to go back to.
  final AiPartDetails found;

  /// Of the brand in [details].
  final String? brandLogo;
  final List<PartPhoto> photos;
  final EditPartPhotos? onEditPhotos;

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
  late var _suggested = _details.suggestedVehicles;
  late var _fitments = _details.fitments;
  late var _photos = widget.photos;

  AiPartDetails get _details => widget.details;

  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _brand,
      _oem,
      _quantity,
      _description,
      _storage,
      _price,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Whether leaving now would lose something.
  bool get changed =>
      _name.text != _details.partName ||
      _brand.text != _details.brand ||
      _oem.text != _details.oemNumber ||
      _quantity.text != '${_details.quantity}' ||
      _description.text != _details.description ||
      _storage.text != _details.storageLocation ||
      parsePriceCents(_price.text) != _details.priceCents ||
      _category.id != _details.categoryId ||
      _category.slug != _details.categorySlug ||
      _condition != _details.condition ||
      _suggested != _details.suggestedVehicles ||
      _fitments != _details.fitments ||
      _photos != widget.photos;

  /// Back to what the AI found. The price, stock, storage location and
  /// photos are the seller's own and stay.
  void reset() {
    final found = widget.found;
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
      _suggested = found.suggestedVehicles;
      _fitments = found.fitments;
    });
    // Clears the errors of what was replaced.
    _form.currentState!.validate();
  }

  void _step(int by) {
    final now = int.tryParse(_quantity.text.trim()) ?? 1;
    _quantity.text = '${(now + by).clamp(1, maxListingQuantity)}';
  }

  /// What the fields hold, or null after showing what is wrong.
  ({AiPartDetails details, List<PartPhoto> photos})? save() {
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      Scrollable.ensureVisible(
        invalid.first.context,
        duration: const Duration(milliseconds: 300),
        alignment: 0.3,
      );
      return null;
    }
    return (
      details: AiPartDetails(
        partName: _name.text.trim(),
        categoryName: _category.name,
        categorySlug: _category.slug,
        categoryId: _category.id,
        brand: _brand.text.trim(),
        oemNumber: _oem.text.trim(),
        condition: _condition,
        priceCents: parsePriceCents(_price.text),
        quantity: int.parse(_quantity.text.trim()),
        description: _description.text.trim(),
        storageLocation: _storage.text.trim(),
        suggestedVehicles: _suggested,
        fitments: _fitments,
      ),
      photos: _photos,
    );
  }

  Future<void> _pickCategory() async {
    final picked = await pickListingCategory(context, selectedId: _category.id);
    if (picked == null || !mounted) return;
    setState(
      () => _category = (
        id: picked.id,
        slug: picked.slug,
        name: picked.name(_lang),
      ),
    );
  }

  Future<void> _pickVehicles() async {
    final picked = await pickListingVehicles(context, selected: _fitments);
    if (picked != null && mounted) setState(() => _fitments = picked);
  }

  Future<void> _editPhotos() async {
    final photos = await widget.onEditPhotos!(_photos);
    if (photos == null || photos.isEmpty || !mounted) return;
    setState(() => _photos = photos);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? tooShort(String? value, int min) =>
        (value ?? '').trim().length < min ? l10n.listingTooShort(min) : null;

    final logo = widget.brandLogo;

    return Form(
      key: _form,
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
              // The logo goes when another brand is typed.
              onChanged: (_) => setState(() {}),
              prefix: logo != null && _brand.text == _details.brand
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
              // Never cuts a longer text that is already there.
              maxLength: math.max(
                _descriptionLength,
                _details.description.length,
              ),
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
            icon: Icons.directions_car_outlined,
            label: l10n.listingFitmentSection,
            child: _vehicles(l10n),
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
      onChanged: (value) => setState(() => _condition = value),
    );
  }

  Widget _quantityField(AppLocalizations l10n) {
    Widget button(IconData icon, String tooltip, int by) => IconButton(
      onPressed: () => _step(by),
      tooltip: tooltip,
      icon: Icon(icon, color: AiColors.violet, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: AiColors.lavender,
        minimumSize: const Size.square(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 190),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            button(Icons.remove_rounded, l10n.cartDecrease, -1),
            Expanded(
              child: TextFormField(
                key: const ValueKey('ai-quantity'),
                controller: _quantity,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: aiValueStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                decoration: aiFieldDecoration(),
                validator: (value) => listingQuantityError(l10n, value),
              ),
            ),
            button(Icons.add_rounded, l10n.cartIncrease, 1),
          ],
        ),
      ),
    );
  }

  Widget _vehicles(AppLocalizations l10n) {
    Widget chip(String name, VoidCallback onDeleted) => InputChip(
      label: Text(name),
      backgroundColor: SellerColors.purpleSoft,
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: SellerColors.title,
        fontWeight: FontWeight.w600,
      ),
      onDeleted: () => setState(onDeleted),
      deleteButtonTooltipMessage: l10n.listingFitmentRemove(name),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final vehicle in _suggested)
              chip(
                vehicle.name,
                () => _suggested = [
                  for (final other in _suggested)
                    if (other != vehicle) other,
                ],
              ),
            for (final fitment in _fitments)
              chip(
                fitment.label,
                () => _fitments = [
                  for (final other in _fitments)
                    if (other != fitment) other,
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        _button(Icons.add_rounded, l10n.listingFitmentAdd, _pickVehicles),
      ],
    );
  }

  Widget _images(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AiPhotoStrip(_photos, size: 64),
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
