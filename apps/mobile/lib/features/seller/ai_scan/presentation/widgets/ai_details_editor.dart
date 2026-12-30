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
import 'ai_analysis_art.dart';
import 'ai_form_fields.dart';
import 'ai_results_widgets.dart';

/// How much of the details must be there.
enum DetailsCheck {
  /// Only a name; the rest may wait.
  draft,

  /// What the AI should have found. What it can't know may stay empty: the
  /// steps after the review ask for it.
  review,

  /// Everything a part on sale needs.
  sale,
}

/// The details of a part as fields: on the review of a new part, and where a
/// listing is edited. The vehicles and the parcel have their own cards.
class AiDetailsEditor extends StatefulWidget {
  const AiDetailsEditor({
    super.key,
    required this.details,
    required this.found,
    required this.images,
    required this.onChanged,
    this.brandLogo,
    this.listing = false,
  });

  /// What the fields start with, then follows them through [onChanged].
  final AiPartDetails details;

  /// What the AI found, to go back to.
  final AiPartDetails found;

  /// Of the brand in [details].
  final String? brandLogo;

  /// The photos, with what changes them.
  final Widget images;

  /// With the labels of "Edit Part Information".
  final bool listing;

  /// After every change, checked or not.
  final ValueChanged<AiPartDetails> onChanged;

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
    math.max(
      widget.details.description.length,
      widget.found.description.length,
    ),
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

  /// The last one asked for: an error stays until its field passes it.
  var _check = DetailsCheck.review;

  /// Whether every field is right; shows and scrolls to what is not.
  bool validate([DetailsCheck check = DetailsCheck.review]) {
    _check = check;
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isEmpty) return true;
    Scrollable.ensureVisible(
      invalid.first.context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.3,
    );
    return false;
  }

  Future<void> _pickCategory(FormFieldState<String> field) async {
    final picked = await pickListingCategory(context, selectedId: _category.id);
    if (picked == null || !mounted) return;
    _category = (id: picked.id, slug: picked.slug, name: picked.name(_lang));
    field.didChange(picked.id);
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? tooShort(String? value, int min) =>
        (value ?? '').trim().length < min ? l10n.listingTooShort(min) : null;
    // Of a field that may be empty: until [check], or always on a draft.
    String? unlessEmpty(
      String? value,
      DetailsCheck check,
      String? Function() error,
    ) => (value ?? '').trim().isEmpty && _check.index < check.index
        ? null
        : error();

    final logo = widget.brandLogo;
    final listing = widget.listing;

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
              // Not even a draft is without a name.
              validator: (value) =>
                  _check == DetailsCheck.draft && value!.trim().isNotEmpty
                  ? null
                  : tooShort(value, minListingTitleLength),
            ),
          ),
          AiFieldRow(
            icon: Icons.apartment_rounded,
            label: listing ? l10n.editPartBrand : l10n.listingBrandLabel,
            child: AiTextField(
              controller: _brand,
              hint: l10n.listingBrandHint,
              capitalization: TextCapitalization.words,
              prefix: logo != null
                  ? Image.asset(logo, height: 20, excludeFromSemantics: true)
                  : null,
              validator: (value) => unlessEmpty(
                value,
                DetailsCheck.review,
                () => (value ?? '').trim().isEmpty
                    ? l10n.listingRequiredBrand
                    : null,
              ),
            ),
          ),
          AiFieldRow(
            icon: CupertinoIcons.barcode,
            label: listing ? l10n.listingOemLabel : l10n.aiResultsOem,
            child: AiTextField(
              controller: _oem,
              hint: l10n.listingOemHint,
              capitalization: TextCapitalization.characters,
              validator: (value) => unlessEmpty(
                value,
                DetailsCheck.review,
                () => (value ?? '').trim().isEmpty
                    ? l10n.listingRequiredOem
                    : null,
              ),
            ),
          ),
          AiFieldRow(
            icon: Icons.layers_outlined,
            label: listing ? l10n.editPartCategory : l10n.listingCategoryLabel,
            child: _categoryField(l10n),
          ),
          AiFieldRow(
            icon: Icons.verified_user_outlined,
            label: l10n.listingConditionLabel,
            child: _conditionField(l10n, good: listing && _condition != null),
          ),
          AiFieldRow(
            icon: Icons.inventory_2_outlined,
            label: listing ? l10n.previewQuantity : l10n.listingQuantityLabel,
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
              validator: (value) => _check == DetailsCheck.draft
                  ? null
                  : unlessEmpty(
                      value,
                      DetailsCheck.sale,
                      () => tooShort(value, minListingDescriptionLength),
                    ),
            ),
          ),
          AiFieldRow(
            icon: Icons.euro_rounded,
            label: l10n.aiResultsPrice,
            child: AiTextField(
              controller: _price,
              hint: priceText(4990, _lang),
              keyboard: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) => unlessEmpty(
                value,
                DetailsCheck.sale,
                () => listingPriceError(l10n, value),
              ),
            ),
          ),
          AiFieldRow(
            icon: Icons.image_outlined,
            label: l10n.addPartImagesSection,
            child: widget.images,
          ),
        ],
      ),
    );
  }

  Widget _categoryField(AppLocalizations l10n) {
    final name = _category.name;
    return FormField<String>(
      validator: (_) => _check == DetailsCheck.sale && _category.id == null
          ? l10n.listingRequiredCategory
          : null,
      builder: (field) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => _pickCategory(field),
          borderRadius: BorderRadius.circular(9),
          child: InputDecorator(
            decoration: aiFieldDecoration(
              suffix: _arrow,
            ).copyWith(errorText: field.errorText),
            child: Text(
              name.isEmpty ? l10n.addPartChoose : name,
              style: aiValueStyle,
            ),
          ),
        ),
      ),
    );
  }

  /// Short, as buyers read it on a phone; the listing form takes more.
  static const _descriptionLength = 200;

  static const _arrow = Icon(
    Icons.keyboard_arrow_down_rounded,
    color: AiColors.navy,
  );

  Widget _conditionField(AppLocalizations l10n, {bool good = false}) {
    // The theme's font: a bare style falls back to the platform's.
    final style = (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
        .merge(aiValueStyle)
        .copyWith(
          color: good ? AiColors.green : null,
          fontWeight: good ? FontWeight.w700 : null,
        );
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
      decoration: aiFieldDecoration(good: good),
      validator: (value) => _check == DetailsCheck.sale && value == null
          ? l10n.listingRequiredCondition
          : null,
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
}
