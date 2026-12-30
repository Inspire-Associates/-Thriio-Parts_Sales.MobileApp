import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../ai_scan/domain/ai_identification.dart';
import '../../../ai_scan/domain/part_packaging.dart';
import '../../../ai_scan/presentation/widgets/ai_analysis_art.dart';
import '../../../ai_scan/presentation/widgets/ai_results_widgets.dart';
import '../../../ai_scan/presentation/widgets/ai_step_bar.dart';
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../../dashboard/presentation/providers/seller_dashboard_providers.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart'
    show formatMoney;
import '../../../registration/presentation/widgets/seller_ui.dart'
    show SellerLoadError, SellerLoading;
import '../../domain/seller_listing.dart';
import '../listing_submission.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_widgets.dart';

/// What the preview shows, and publishes.
class ListingPreviewRequest {
  const ListingPreviewRequest({
    required this.part,
    this.brandLogo,
    this.withAi = false,
  });

  /// Nothing is missing from it.
  final NewListing part;
  final String? brandLogo;

  /// The last of the AI steps; else opened from the form.
  final bool withAi;
}

/// How the preview was left: with the id of the new listing (on sale, or kept
/// as a draft), or to change it. Null is back.
typedef ListingPreviewAnswer = ({String? listingId, bool edit});

/// "Listing Preview": the whole part as it goes on sale, then "Publish
/// Listing". Nothing is created before that.
class ListingPreviewScreen extends ConsumerStatefulWidget {
  const ListingPreviewScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onAnswer,
  });

  /// Its back button is replaced by this page's own.
  final AiTopBar topBar;
  final ListingPreviewRequest request;
  final ValueChanged<ListingPreviewAnswer?> onAnswer;

  @override
  ConsumerState<ListingPreviewScreen> createState() =>
      _ListingPreviewScreenState();
}

class _ListingPreviewScreenState extends ConsumerState<ListingPreviewScreen> {
  var _publishing = false;

  late final _part = widget.request.part.asListing;

  Future<void> _publish() async {
    if (_publishing) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _publishing = true);
    try {
      final (:listing, :problem) = await submitNewListing(
        ref.read(sellerListingsRepositoryProvider),
        widget.request.part,
      );
      if (!mounted) return;
      ref.invalidate(sellerListingsProvider);
      ref.invalidate(sellerDashboardProvider);
      // On sale, "Listing Published!" says so.
      if (problem != null) {
        showAuthSnackBar(
          context,
          l10n.addPartSavedAsDraft(listingFailureMessage(l10n, problem)),
        );
      }
      // Still busy while the page closes: a second tap must not publish again.
      widget.onAnswer((listingId: listing.id, edit: false));
    } on ListingFailure catch (failure) {
      if (!mounted) return;
      setState(() => _publishing = false);
      // Its buttons, to try again at once.
      showAuthSnackBar(
        context,
        listingFailureMessage(l10n, failure),
        above: 70,
      );
    }
  }

  void _back() {
    if (!_publishing) widget.onAnswer(null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bar = widget.topBar;
    return PopScope(
      canPop: !_publishing,
      child: AiResultsFrame(
        topBar: AiTopBar(
          logo: bar.logo,
          onBack: _back,
          onNotifications: bar.onNotifications,
          onCart: bar.onCart,
          cartCount: bar.cartCount,
        ),
        step: widget.request.withAi ? AiAddStep.publish : null,
        icon: _previewIcon,
        title: l10n.previewTitle,
        body: l10n.previewBody,
        art: _previewArt,
        artInset: 104,
        cards: [
          _PreviewCards(part: _part, brandLogo: widget.request.brandLogo),
        ],
        editLabel: l10n.previewEdit,
        useIcon: Icons.send_rounded,
        useLabel: l10n.addPartSubmit,
        busy: _publishing,
        onEdit: () => widget.onAnswer((listingId: null, edit: true)),
        onUse: _publish,
      ),
    );
  }
}

const _previewIcon = Icon(
  Icons.visibility_outlined,
  color: AiColors.violet,
  size: 40,
);

const _previewArt = Image(
  image: AssetImage('assets/images/listing_preview/clipboard.png'),
  width: 181,
);

/// "View Listing": the same preview of a listing that is saved already, so
/// without "Publish Listing".
class SavedListingPreviewScreen extends ConsumerWidget {
  const SavedListingPreviewScreen({
    super.key,
    required this.id,
    required this.topBar,
    this.onEdit,
    this.found,
    this.title,
    this.body,
  });

  final String id;
  final AiTopBar topBar;

  /// Null when it can't be changed any more.
  final VoidCallback? onEdit;

  /// By the AI, for the logo of the brand.
  final AiIdentification? found;

  /// In place of the preview's own.
  final String? title;
  final String? body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(sellerListingProvider(id))
        .when(
          skipLoadingOnReload: true,
          loading: () => const SellerLoading(),
          error: (error, _) => SellerLoadError(
            error: error,
            onRetry: () => ref.invalidate(sellerListingProvider(id)),
          ),
          data: (part) => AiResultsFrame(
            topBar: topBar,
            icon: _previewIcon,
            title: title ?? l10n.previewTitle,
            body: body ?? l10n.previewSavedBody,
            art: _previewArt,
            artInset: 104,
            cards: [
              if (part.status != ListingStatus.published)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ListingStatusPill(status: part.status),
                ),
              _PreviewCards(
                part: part,
                brandLogo: found?.logoOf(part.brand ?? ''),
              ),
              if ((part.storageLocation ?? '').trim() case final place
                  when place.isNotEmpty)
                _StorageCard(place),
            ],
            useIcon: Icons.edit_outlined,
            useLabel: onEdit == null ? null : l10n.previewEdit,
            onUse: onEdit,
          ),
        );
  }
}

/// Where the part is kept: for the seller, to find it once it is sold.
class _StorageCard extends StatelessWidget {
  const _StorageCard(this.place);

  final String place;

  @override
  Widget build(BuildContext context) => AiCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        AiCardTitle(
          icon: Icons.location_on_outlined,
          text: AppLocalizations.of(context).aiResultsStorage,
        ),
        _Boxed(child: Text(place, style: aiValueStyle)),
      ],
    ),
  );
}

/// The whole part, on cards.
class _PreviewCards extends ConsumerStatefulWidget {
  const _PreviewCards({required this.part, this.brandLogo});

  final SellerListing part;
  final String? brandLogo;

  @override
  ConsumerState<_PreviewCards> createState() => _PreviewCardsState();
}

class _PreviewCardsState extends ConsumerState<_PreviewCards> {
  /// More vehicles than this wait behind "Show all".
  static const _fewVehicles = 6;

  var _allVehicles = false;

  SellerListing get _part => widget.part;
  String get _brand => _part.brand?.trim() ?? '';
  String get _oem => _part.oemNumber?.trim() ?? '';

  String get _lang => Localizations.localeOf(context).languageCode;

  String get _price {
    final cents = _part.priceCents ?? 0;
    // Whole euros without the cents.
    return formatMoney(cents, _lang, decimals: cents % 100 == 0 ? 0 : 2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      spacing: 10,
      children: [
        _summary(l10n),
        _details(l10n),
        _vehicles(l10n),
        _packagingAndDescription(l10n),
      ],
    );
  }

  // ---- photos and price

  Widget _summary(AppLocalizations l10n) {
    final condition = _part.condition;
    return AiCard(
      child: _PhotoGallery(
        photos: _part.photos,
        beside: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 7,
          children: [
            Text(
              _part.title.trim().replaceFirst(' (', '\n('),
              style: aiHeadingStyle.copyWith(fontSize: 18, height: 1.2),
            ),
            if (_brand.isNotEmpty)
              AiBrand(name: _brand, logo: widget.brandLogo),
            if (_oem.isNotEmpty) AiOemPill(_oem),
            if (condition != null)
              AiPill(
                color: AiColors.greenSoft,
                icon: const AiCheck(radius: 8.5),
                child: Text(
                  l10n.priceCondition(listingConditionLabel(l10n, condition)),
                  style: aiValueStyle.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AiColors.lavender,
                borderRadius: BorderRadius.circular(18),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _price,
                  key: const ValueKey('preview-price'),
                  style: aiHeadingStyle.copyWith(
                    fontSize: 23,
                    color: AiColors.violet,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- details

  Widget _details(AppLocalizations l10n) {
    final category = ref
        .watch(listingCategoriesProvider)
        .value
        ?.where((category) => category.id == _part.categoryId)
        .firstOrNull;
    final condition = _part.condition;
    final cells = [
      _Detail(
        Icons.layers_outlined,
        l10n.listingCategoryLabel,
        category?.name(_lang) ?? '…',
      ),
      _Detail(
        Icons.sell_outlined,
        l10n.listingBrandLabel,
        _brand.isEmpty ? '–' : _brand,
      ),
      _Detail(
        CupertinoIcons.barcode,
        l10n.previewPartNumber,
        _oem.isEmpty ? '–' : _oem,
        oneLine: true,
      ),
      _Detail(
        Icons.verified_user_outlined,
        l10n.listingConditionLabel,
        condition == null ? '–' : listingConditionLabel(l10n, condition),
      ),
      _Detail(
        Icons.inventory_2_outlined,
        l10n.previewQuantity,
        '${_part.quantity}',
      ),
      _Detail(
        Icons.workspace_premium_outlined,
        l10n.aiResultsPrice,
        _price,
        oneLine: true,
        bold: true,
      ),
    ];

    return AiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: Icons.description_outlined,
            text: l10n.previewDetails,
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              // Two in a row on a small phone or with large text.
              final columns =
                  constraints.maxWidth <
                      MediaQuery.textScalerOf(context).scale(320)
                  ? 2
                  : 3;
              return Column(
                children: [
                  for (var row = 0; row < cells.length; row += columns) ...[
                    if (row > 0) const Divider(height: 1, color: AiColors.line),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = row; i < row + columns; i++) ...[
                            if (i > row)
                              const VerticalDivider(
                                width: 1,
                                indent: 8,
                                endIndent: 8,
                                color: AiColors.line,
                              ),
                            Expanded(child: cells[i]),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ---- vehicles

  Widget _vehicles(AppLocalizations l10n) {
    final all = _part.fitments;
    final shown = _allVehicles || all.length <= _fewVehicles
        ? all
        : all.take(_fewVehicles).toList();

    Widget vehicle(ListingFitment fitment) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AiCheck(radius: 8),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            fitment.label,
            style: aiValueStyle.copyWith(fontSize: 13.5, height: 1.25),
          ),
        ),
      ],
    );

    return AiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: Icons.directions_car_outlined,
            text: l10n.previewVehicles,
          ),
          const SizedBox(height: 8),
          _Boxed(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    all.length == 1 ||
                        constraints.maxWidth <
                            MediaQuery.textScalerOf(context).scale(290)
                    ? 1
                    : 2;
                return Column(
                  spacing: 9,
                  children: [
                    for (var i = 0; i < shown.length; i += columns)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          for (var j = i; j < i + columns; j++)
                            Expanded(
                              child: j < shown.length
                                  ? vehicle(shown[j])
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
          if (shown.length < all.length)
            TextButton(
              onPressed: () => setState(() => _allVehicles = true),
              style: TextButton.styleFrom(foregroundColor: AiColors.violet),
              child: Text(l10n.previewShowAll(all.length)),
            ),
        ],
      ),
    );
  }

  // ---- packaging and description

  Widget _packagingAndDescription(AppLocalizations l10n) {
    final description = _part.description.trim();
    final packaging = _packaging(l10n);
    final text = AiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: Icons.description_outlined,
            text: l10n.listingDescriptionLabel,
            fontSize: 16,
          ),
          const SizedBox(height: 8),
          _Boxed(
            child: Text(
              description,
              style: aiValueStyle.copyWith(fontSize: 13.5, height: 1.35),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // A long text would be a very tall half: it gets the full width.
        if (description.length > 200 ||
            constraints.maxWidth <
                MediaQuery.textScalerOf(context).scale(330)) {
          return Column(spacing: 10, children: [packaging, text]);
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 9,
            children: [
              Expanded(child: packaging),
              Expanded(child: text),
            ],
          ),
        );
      },
    );
  }

  Widget _packaging(AppLocalizations l10n) {
    final packaging = _part.packaging;
    final perUnit = packaging.inInches ? 2.54 : 1.0;
    String number(double value, int decimals) {
      final text = value.toStringAsFixed(decimals);
      return _lang == 'fr' ? text.replaceAll('.', ',') : text;
    }

    String side(double? cm) => cm == null ? '–' : number(cm / perUnit, 1);
    final sides = [packaging.lengthCm, packaging.widthCm, packaging.heightCm];

    Widget line(IconData icon, String text, [String? below]) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AiColors.violet, size: 20),
        const SizedBox(width: 9),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: text,
              children: [
                if (below != null)
                  TextSpan(
                    text: '\n$below',
                    style: const TextStyle(color: AiColors.text),
                  ),
              ],
            ),
            style: aiValueStyle.copyWith(fontSize: 13.5, height: 1.35),
          ),
        ),
      ],
    );

    final lines = [
      if (sides.any((cm) => cm != null))
        line(
          Icons.straighten_rounded,
          '${sides.map(side).join(' × ')} '
          '${packaging.inInches ? l10n.packagingInch : l10n.packagingCm}',
        ),
      if (packaging.weightKg case final kg?)
        line(Icons.scale_outlined, '${number(kg, 2)} ${l10n.packagingKg}'),
      for (final option in PackingOption.values)
        if (packaging.options.contains(option))
          switch (option) {
            PackingOption.standard => line(
              Icons.inventory_2_outlined,
              l10n.packagingStandard,
              '(${l10n.packagingStandardBody})',
            ),
            PackingOption.fragile => line(
              Icons.shield_outlined,
              l10n.packagingFragile,
              '(${l10n.packagingFragileBody})',
            ),
            PackingOption.water => line(
              Icons.umbrella_outlined,
              l10n.packagingWater,
              '(${l10n.packagingWaterBody})',
            ),
          },
      if (packaging.notes.trim().isNotEmpty)
        line(Icons.notes_rounded, packaging.notes.trim()),
    ];

    return AiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiCardTitle(
            icon: Icons.inventory_2_outlined,
            text: l10n.previewPackaging,
            fontSize: 16,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: lines.isEmpty
                ? Text(
                    l10n.previewNoPackaging,
                    style: aiValueStyle.copyWith(
                      color: AiColors.waiting,
                      fontSize: 13.5,
                    ),
                  )
                : Column(spacing: 9, children: lines),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

/// The photos: a large one to swipe, its dots, and the others below. A tap
/// opens it over the whole screen.
class _PhotoGallery extends StatefulWidget {
  const _PhotoGallery({required this.photos, required this.beside});

  final List<ListingPhoto> photos;

  /// To the right of the large photo; below it when there is no room.
  final Widget beside;

  @override
  State<_PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<_PhotoGallery> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _enlarge() async {
    final shown = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _FullPhotos(photos: widget.photos, initial: _index),
      ),
    );
    if (shown != null && mounted) _pages.jumpToPage(shown);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = widget.photos;
    final large = AspectRatio(
      aspectRatio: 1.2,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: photos.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (_, index) => Semantics(
                image: true,
                label: l10n.previewPhoto(index + 1, photos.length),
                child: GestureDetector(
                  onTap: _enlarge,
                  child: _photo(photos[index]),
                ),
              ),
            ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconButton(
                tooltip: l10n.previewExpand,
                onPressed: _enlarge,
                iconSize: 19,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AiColors.navy,
                  fixedSize: const Size.square(34),
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.open_in_full_rounded),
              ),
            ),
            if (photos.length > 1)
              Align(
                alignment: const Alignment(0, 0.92),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [
                      for (var i = 0; i < photos.length; i++)
                        CircleAvatar(
                          radius: 3.2,
                          backgroundColor: i == _index
                              ? AiColors.violet
                              : const Color(0xFFC9C3EA),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth < MediaQuery.textScalerOf(context).scale(270)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [large, widget.beside],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 185, child: large),
                    const SizedBox(width: 10),
                    Expanded(flex: 165, child: widget.beside),
                  ],
                ),
        ),
        if (photos.length > 1) ...[
          const SizedBox(height: 9),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (_, index) => _thumbnail(l10n, index),
            ),
          ),
        ],
      ],
    );
  }

  Widget _thumbnail(AppLocalizations l10n, int index) {
    final selected = index == _index;
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.previewPhoto(index + 1, widget.photos.length),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('preview-thumbnail-$index'),
        onTap: () => _pages.animateToPage(
          index,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
        child: Container(
          width: 66,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? AiColors.violet : AiColors.line,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: _photo(widget.photos[index], cacheWidth: 200),
          ),
        ),
      ),
    );
  }
}

Widget _photo(
  ListingPhoto photo, {
  BoxFit fit = BoxFit.cover,
  int? cacheWidth,
}) => Image(
  image: ResizeImage.resizeIfNeeded(cacheWidth, null, switch (photo) {
    ListingPhoto(:final bytes?) => MemoryImage(bytes),
    ListingPhoto(:final asset?) => AssetImage(asset),
    _ => NetworkImage(resolveMediaUrl(photo.url ?? '')),
  }),
  fit: fit,
  gaplessPlayback: true,
  errorBuilder: (_, _, _) => const ColoredBox(
    color: AiColors.lavender,
    child: Center(child: Icon(Icons.image_outlined, color: AiColors.violet)),
  ),
);

/// The photos on black, to swipe and zoom. Pops the one last shown.
class _FullPhotos extends StatefulWidget {
  const _FullPhotos({required this.photos, required this.initial});

  final List<ListingPhoto> photos;
  final int initial;

  @override
  State<_FullPhotos> createState() => _FullPhotosState();
}

class _FullPhotosState extends State<_FullPhotos> {
  late final _pages = PageController(initialPage: widget.initial);
  late var _index = widget.initial;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_index);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          title: Text(
            '${_index + 1} / ${widget.photos.length}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
        body: SafeArea(
          child: PageView.builder(
            controller: _pages,
            itemCount: widget.photos.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (_, index) => InteractiveViewer(
              maxScale: 5,
              child: SizedBox.expand(
                child: _photo(widget.photos[index], fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon, what it is, and the value below.
class _Detail extends StatelessWidget {
  const _Detail(
    this.icon,
    this.label,
    this.value, {
    this.oneLine = false,
    this.bold = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Shrinks instead of wrapping: a number.
  final bool oneLine;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      value,
      style: aiValueStyle.copyWith(
        fontSize: 13.5,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      ),
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AiColors.violet, size: 22),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: aiValueStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (oneLine)
                    FittedBox(fit: BoxFit.scaleDown, child: text)
                  else
                    text,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Boxed extends StatelessWidget {
  const _Boxed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AiColors.line, width: 1.2),
    ),
    child: child,
  );
}
