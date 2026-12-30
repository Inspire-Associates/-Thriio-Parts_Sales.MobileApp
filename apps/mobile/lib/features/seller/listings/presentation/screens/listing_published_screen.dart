import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../ai_scan/domain/ai_identification.dart';
import '../../../ai_scan/presentation/widgets/ai_analysis_art.dart';
import '../../../ai_scan/presentation/widgets/ai_results_widgets.dart';
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart'
    show formatMoney;
import '../../domain/seller_listing.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_widgets.dart';
import 'listing_editor_screen.dart';

const _page = Color(0xFFFCFBFF);

/// "Listing Published!": after a new part went on sale. A part that was only
/// kept as a draft (the seller isn't verified yet) opens in the editor. Once
/// the part is edited from here, it says "Listing Updated!" instead.
class ListingPublishedScreen extends ConsumerStatefulWidget {
  const ListingPublishedScreen({
    super.key,
    required this.id,
    required this.logo,
    required this.onView,
    required this.onEdit,
    required this.onAddAnother,
    required this.onMyListings,
    this.found,
  });

  final String id;
  final Widget logo;

  /// By the AI, for the logo of the brand.
  final AiIdentification? found;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onAddAnother;
  final VoidCallback onMyListings;

  @override
  ConsumerState<ListingPublishedScreen> createState() =>
      _ListingPublishedScreenState();
}

class _ListingPublishedScreenState
    extends ConsumerState<ListingPublishedScreen> {
  /// As it went on sale: saved again since, it was edited.
  SellerListing? _published;

  @override
  Widget build(BuildContext context) {
    final ListingPublishedScreen(:id, :logo, :found) = widget;
    final listing = ref.watch(sellerListingProvider(id));
    if (listing.isLoading && !listing.hasValue) {
      return const Scaffold(
        backgroundColor: _page,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final part = listing.value;
    // The editor also says so when the listing can't be loaded.
    if (part == null || part.status != ListingStatus.published) {
      // Taken off sale: it can be published anew.
      if (part != null) _published = null;
      return ListingEditorScreen(
        id: id,
        topBar: AiTopBar(logo: logo),
        found: found,
      );
    }

    final edited = part.updatedAt != (_published ??= part).updatedAt;
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _page,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
                    _Header(
                      logo: logo,
                      title: edited ? l10n.updatedTitle : l10n.publishedTitle,
                      body: edited ? l10n.updatedBody : l10n.publishedBody,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(9, 20, 9, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _PartCard(
                            part: part,
                            brandLogo: found?.logoOf(part.brand ?? ''),
                          ),
                          const SizedBox(height: 12),
                          _LiveBanner(l10n.publishedLive),
                          const SizedBox(height: 10),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 9,
                              children: [
                                // Once edited, only this one: the listing can
                                // be edited again from there.
                                _Action(
                                  icon: Icons.visibility_outlined,
                                  label: l10n.publishedView,
                                  hint: edited ? l10n.updatedViewHint : null,
                                  onTap: () {
                                    // "Changes saved" would cover the button
                                    // to edit on the next page.
                                    ScaffoldMessenger.of(context)
                                        .removeCurrentSnackBar();
                                    widget.onView();
                                  },
                                ),
                                if (!edited)
                                  _Action(
                                    icon: Icons.edit_outlined,
                                    label: l10n.previewEdit,
                                    onTap: widget.onEdit,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: widget.onAddAnother,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF4A00EE),
                              minimumSize: const Size(0, 52),
                              shape: _buttonShape,
                            ),
                            child: _ButtonLabel(
                              icon: Icons.add_circle_outline_rounded,
                              text: l10n.publishedAddAnother,
                              color: Colors.white,
                              iconColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: widget.onMyListings,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              minimumSize: const Size(0, 52),
                              side: const BorderSide(
                                color: AiColors.violet,
                                width: 1.2,
                              ),
                              shape: _buttonShape,
                            ),
                            child: _ButtonLabel(
                              icon: Icons.grid_view_outlined,
                              text: l10n.publishedMyListings,
                              color: AiColors.navy,
                              iconColor: AiColors.violet,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final _buttonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(13),
);

/// The logo, the picture with its tick, and the text below the tick.
class _Header extends StatelessWidget {
  const _Header({required this.logo, required this.title, required this.body});

  final Widget logo;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            ExcludeSemantics(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                // On a tablet the picture ends before the screen does.
                shaderCallback: LinearGradient(
                  colors: [
                    if (width < MediaQuery.widthOf(context))
                      Colors.transparent
                    else
                      Colors.black,
                    Colors.black,
                    Colors.black,
                    if (width < MediaQuery.widthOf(context))
                      Colors.transparent
                    else
                      Colors.black,
                  ],
                  stops: const [0, 0.12, 0.88, 1],
                ).createShader,
                child: Image.asset(
                  'assets/images/listing_published/hero.png',
                  width: width,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.only(top: 2), child: logo),
            Padding(
              // Just below the tick, however wide the picture is.
              padding: EdgeInsets.fromLTRB(20, width * 0.385, 20, 0),
              child: Column(
                children: [
                  Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        style: aiHeadingStyle.copyWith(
                          fontSize: 28,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 270),
                    child: Text(
                      body,
                      textAlign: TextAlign.center,
                      style: aiValueStyle.copyWith(
                        color: AiColors.text,
                        fontSize: 15,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PartCard extends StatelessWidget {
  const _PartCard({required this.part, this.brandLogo});

  final SellerListing part;
  final String? brandLogo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cents = part.priceCents ?? 0;
    final condition = part.condition;
    final brand = part.brand?.trim() ?? '';
    final oem = part.oemNumber?.trim() ?? '';
    return AiCard(
      padding: 8,
      child: Row(
        children: [
          Expanded(
            flex: 156,
            child: part.photos.length > 1
                ? AiPhotoGallery(
                    // Edited photos start at the first one again.
                    key: ValueKey(
                      [for (final p in part.photos) p.id].join(','),
                    ),
                    images: [
                      for (final photo in part.photos)
                        ListingPicture(photo: photo, size: 200, radius: 0),
                    ],
                  )
                : AspectRatio(
                    aspectRatio: 1.13,
                    child: ListingPicture(photo: part.cover, size: 156),
                  ),
          ),
          const SizedBox(width: 9),
          Expanded(
            flex: 192,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _LiveBadge(l10n.publishedLiveBadge),
                ),
                Text(
                  part.title.trim().replaceFirst(' (', '\n('),
                  style: aiHeadingStyle.copyWith(fontSize: 17, height: 1.15),
                ),
                if (brand.isNotEmpty) AiBrand(name: brand, logo: brandLogo),
                if (oem.isNotEmpty) AiOemPill(oem),
                if (condition != null)
                  AiPill(
                    color: AiColors.greenSoft,
                    icon: const AiCheck(radius: 7.5),
                    child: Text(
                      l10n.priceCondition(
                        listingConditionLabel(l10n, condition),
                      ),
                      style: aiValueStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AiColors.lavender,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      // Whole euros without the cents.
                      formatMoney(
                        cents,
                        Localizations.localeOf(context).languageCode,
                        decimals: cents % 100 == 0 ? 0 : 2,
                      ),
                      style: aiHeadingStyle.copyWith(
                        fontSize: 20,
                        color: AiColors.violet,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFF0BC46C),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: aiValueStyle.copyWith(
        color: Colors.white,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _LiveBanner extends StatelessWidget {
  const _LiveBanner(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFE6F9E7),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 9,
      children: [
        const Icon(Icons.sensors_rounded, color: AiColors.check, size: 24),
        Flexible(child: Text(text, style: aiValueStyle.copyWith(fontSize: 14))),
      ],
    ),
  );
}

/// One of the tiles, an icon over its name; with a [hint], a wide one with the
/// icon beside the texts.
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.hint,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? hint;

  Widget _small() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 5,
      children: [
        Icon(icon, color: AiColors.violet, size: 28),
        Text(
          label,
          textAlign: TextAlign.center,
          style: aiValueStyle.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _wide(String hint) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      spacing: 12,
      children: [
        Icon(icon, color: AiColors.violet, size: 28),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              Text(
                label,
                style: aiValueStyle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                hint,
                style: aiValueStyle.copyWith(
                  color: AiColors.text,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AiColors.violet),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Expanded(
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F5A00FF),
            blurRadius: 6,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: switch (hint) {
              final hint? => _wide(hint),
              null => _small(),
            },
          ),
        ),
      ),
    ),
  );
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.icon,
    required this.text,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      spacing: 13,
      children: [
        Icon(icon, color: iconColor, size: 24),
        Text(
          text,
          style: aiHeadingStyle.copyWith(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
