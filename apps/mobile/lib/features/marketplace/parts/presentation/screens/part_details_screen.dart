import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/models/part_summary.dart';
import '../../../../../shared/utilities/price_formatter.dart';
import '../../../../../shared/widgets/cards/part_picture.dart';
import '../../../../../shared/widgets/rating/seller_stars.dart';
import '../../../../buyer/cart/application/cart_controller.dart';
import '../../../../buyer/cart/presentation/part_actions.dart';
import '../../../../buyer/saved_parts/application/saved_parts_controller.dart';
import '../../../../buyer/search/presentation/widgets/result_part_card.dart'
    show deliveryLabel;
import '../../application/known_parts_controller.dart';
import '../../application/part_details_providers.dart';
import '../../data/part_details_repository.dart';

/// A part's page: photos, price, the vehicles it fits, its OEM number, the
/// description and the seller, with add to cart. What the phone already
/// knows (from the card tapped) shows while the rest loads.
class PartDetailsScreen extends ConsumerWidget {
  const PartDetailsScreen({super.key, required this.partId});

  static const double _maxContentWidth = 720;

  final String partId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(partDetailsProvider(partId));
    final known = ref.watch(
      knownPartsProvider.select((parts) => parts[partId]),
    );

    final PartDetails? shown =
        details.value ??
        (known == null ? null : PartDetails.fromSummary(known));
    final error = details.error;

    final Widget body;
    if (error is PartNotFound) {
      body = _Message(
        icon: Icons.remove_shopping_cart_outlined,
        title: l10n.partNotFoundTitle,
        body: l10n.partNotFoundBody,
        action: FilledButton(
          onPressed: () => context.go(AppRoutes.buyerSearch),
          child: Text(l10n.searchTitle),
        ),
      );
    } else if (shown == null && error != null) {
      body = _Message(
        icon: Icons.wifi_off_rounded,
        title: l10n.searchErrorTitle,
        body: l10n.partLoadError,
        action: FilledButton(
          onPressed: () => ref.invalidate(partDetailsProvider(partId)),
          child: Text(l10n.searchRetry),
        ),
      );
    } else if (shown == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _Content(
        details: shown,
        loading: details.isLoading,
        failed: error != null,
        onRetry: () => ref.invalidate(partDetailsProvider(partId)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.partDetailsTitle),
        actions: [if (shown != null) _FavouriteButton(part: shown.summary)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: body,
        ),
      ),
      bottomNavigationBar: shown == null || error is PartNotFound
          ? null
          : _BuyBar(part: shown.summary),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.details,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final PartDetails details;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final part = details.summary;
    final language = Localizations.localeOf(context).languageCode;
    final category = language == 'en'
        ? details.categoryNameEn
        : details.categoryNameFr;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _Photos(details: details),
        const SizedBox(height: 16),
        if (loading) const LinearProgressIndicator(minHeight: 2),
        if (failed)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.searchRetry),
            ),
          ),
        Semantics(
          header: true,
          child: Text(
            part.name,
            style: AppTypography.pageHeading.copyWith(fontSize: 21),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              PriceFormatter.format(
                priceInCents: part.priceInCents,
                languageCode: language,
              ),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            _ConditionChip(condition: part.condition),
            if (category != null)
              _Chip(
                icon: Icons.category_outlined,
                label: category,
                background: AppColors.lavender,
                color: AppColors.darkPurple,
              ),
            if (part.brand case final brand? when brand.isNotEmpty)
              Semantics(
                label: '${l10n.partBrand}: $brand',
                excludeSemantics: true,
                child: _Chip(
                  icon: Icons.precision_manufacturing_outlined,
                  label: brand,
                  background: AppColors.surface,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
        if (deliveryLabel(l10n, part) case final days?) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${l10n.partDelivery}: ',
                    children: [
                      TextSpan(
                        text: days,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: '\n${l10n.partDeliveryNote}'),
                    ],
                  ),
                  style: AppTypography.supporting.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (part.oemNumber case final oem? when oem.isNotEmpty) ...[
          const SizedBox(height: 16),
          _OemCard(number: oem),
        ],
        if (details.fitments.isNotEmpty) ...[
          const SizedBox(height: 16),
          _Section(
            icon: Icons.directions_car_outlined,
            title: l10n.partFits,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final fitment in details.fitments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fitment.name,
                            style: AppTypography.body.copyWith(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Large text: the years wrap rather than overflow.
                        Flexible(
                          child: Text(
                            fitment.yearTo == null
                                ? l10n.partYearsFrom('${fitment.yearFrom}')
                                : l10n.partYearsRange(
                                    '${fitment.yearFrom}',
                                    '${fitment.yearTo}',
                                  ),
                            textAlign: TextAlign.end,
                            style: AppTypography.supporting,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  l10n.partFitmentNote,
                  style: AppTypography.supporting.copyWith(
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ] else if (part.vehicle.isNotEmpty) ...[
          const SizedBox(height: 16),
          _Section(
            icon: Icons.directions_car_outlined,
            title: l10n.partFits,
            child: Text(part.vehicle, style: AppTypography.body),
          ),
        ],
        if (details.description.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          _Section(
            icon: Icons.notes_rounded,
            title: l10n.partDescription,
            child: Text(
              details.description,
              style: AppTypography.body.copyWith(fontSize: 15, height: 1.45),
            ),
          ),
        ],
        if (part.sellerName case final seller?) ...[
          const SizedBox(height: 16),
          _Section(
            icon: Icons.storefront_outlined,
            title: l10n.partSeller,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.mint,
                  child: Text(
                    seller.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.darkTeal,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        seller,
                        style: AppTypography.body.copyWith(
                          fontSize: 15,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (part.sellerRating case final rating?) ...[
                        const SizedBox(height: 3),
                        SellerStars(
                          rating: rating,
                          count: part.sellerReviewCount,
                          size: 17,
                        ),
                      ],
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l10n.partSellerVerifiedBody,
                              style: AppTypography.supporting.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Swipeable photos with dots; the card's picture when there are none.
class _Photos extends StatefulWidget {
  const _Photos({required this.details});

  final PartDetails details;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final urls = widget.details.photoUrls;
    final part = widget.details.summary;

    final frame = BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    );

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: frame,
        clipBehavior: Clip.antiAlias,
        child: urls.length < 2
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: PartPicture(part: part, iconSize: 72),
              )
            : Stack(
                children: [
                  PageView.builder(
                    itemCount: urls.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Image.network(
                        resolveMediaUrl(urls[index]),
                        fit: BoxFit.contain,
                        semanticLabel: l10n.partPhoto(index + 1, urls.length),
                        errorBuilder: (_, _, _) => Icon(
                          part.icon,
                          size: 72,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < urls.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _index ? 18 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? AppColors.primary
                                    : AppColors.border,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The OEM number, selectable, with a copy button: buyers check it against
/// their old part or give it to a garage.
class _OemCard extends StatelessWidget {
  const _OemCard({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_2_rounded, color: AppColors.darkTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.partOemNumber,
                  style: AppTypography.supporting.copyWith(
                    fontSize: 12,
                    color: AppColors.darkTeal,
                  ),
                ),
                SelectableText(
                  number,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.partCopyOem,
            icon: const Icon(Icons.copy_rounded, color: AppColors.darkTeal),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: number));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(l10n.partOemCopied),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            },
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppTypography.sectionHeading.copyWith(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ConditionChip extends StatelessWidget {
  const _ConditionChip({required this.condition});

  final PartCondition condition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (condition) {
      PartCondition.brandNew => _Chip(
        label: l10n.partConditionNew,
        background: AppColors.lavender,
        color: AppColors.darkPurple,
      ),
      PartCondition.used => _Chip(
        label: l10n.partConditionUsed,
        background: AppColors.mint,
        color: AppColors.darkTeal,
      ),
      PartCondition.refurbished => _Chip(
        label: l10n.partConditionRefurbished,
        background: AppColors.mint,
        color: AppColors.darkTeal,
      ),
    };
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.background,
    required this.color,
    this.icon,
  });

  final String label;
  final Color background;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouriteButton extends ConsumerWidget {
  const _FavouriteButton({required this.part});

  final PartSummary part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(
      savedPartsProvider.select((ids) => ids.contains(part.id)),
    );
    return IconButton(
      tooltip: saved ? l10n.partRemoveFromFavourites : l10n.partAddToFavourites,
      onPressed: () => toggleSavedPart(context, ref, part),
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: saved ? AppColors.error : AppColors.primary,
      ),
    );
  }
}

/// Price and add to cart, always in reach. Once in the cart, opens it.
class _BuyBar extends ConsumerWidget {
  const _BuyBar({required this.part});

  final PartSummary part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inCart = ref.watch(
      cartProvider.select((cart) => cart.containsKey(part.id)),
    );
    final canBuy = ref.watch(cartAvailableProvider);
    if (!canBuy) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: inCart
              ? OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.cart),
                  icon: const Icon(Icons.shopping_cart_checkout_rounded),
                  label: Text('${l10n.partInCart} · ${l10n.cartView}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.darkTeal,
                    side: const BorderSide(color: AppColors.darkTeal),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: AppTypography.button,
                  ),
                )
              : FilledButton.icon(
                  onPressed: () => addPartToCart(context, ref, part),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: Text(l10n.partAddToCart),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.darkTeal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: AppTypography.button,
                  ),
                ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.secondary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.sectionHeading.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTypography.supporting.copyWith(height: 1.4),
            ),
            const SizedBox(height: 18),
            action,
          ],
        ),
      ),
    );
  }
}
