import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/models/part_summary.dart';
import '../../../../../shared/utilities/price_formatter.dart';
import '../../../../common/account/presentation/screens/details/account_empty_screen.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../../../marketplace/home/data/home_sample_data.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/part_actions.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../application/saved_parts_controller.dart';

/// The parts saved with the heart, newest first.
class SavedPartsScreen extends ConsumerWidget {
  const SavedPartsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final parts = [
      for (final id in ref.watch(savedPartsProvider))
        ?HomeSampleData.featuredParts.where((p) => p.id == id).firstOrNull,
    ];
    final cart = ref.watch(cartProvider);
    final canBuy = ref.watch(cartAvailableProvider);
    final isGuest = ref.watch(currentUserProvider.select((u) => u == null));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.accountSavedParts)),
      body: SafeArea(
        child: parts.isEmpty
            ? AccountEmptyState(
                icon: Icons.favorite_border_rounded,
                message: l10n.accountEmptySavedParts,
              )
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (isGuest) ...[
                        Text(
                          l10n.savedPartsNote,
                          style: AppTypography.supporting,
                        ),
                        const SizedBox(height: 12),
                      ],
                      for (final part in parts)
                        _SavedPartTile(
                          part: part,
                          price: PriceFormatter.format(
                            priceInCents: part.priceInCents,
                            languageCode: language,
                          ),
                          inCart: cart.containsKey(part.id),
                          canBuy: canBuy,
                          onOpen: () =>
                              context.push(AppRoutes.partDetailsFor(part.id)),
                          onAddToCart: () => addPartToCart(context, ref, part),
                          onRemove: () => toggleSavedPart(context, ref, part),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _SavedPartTile extends StatelessWidget {
  const _SavedPartTile({
    required this.part,
    required this.price,
    required this.inCart,
    required this.canBuy,
    required this.onOpen,
    required this.onAddToCart,
    required this.onRemove,
  });

  final PartSummary part;
  final String price;
  final bool inCart;
  final bool canBuy;
  final VoidCallback onOpen;
  final VoidCallback onAddToCart;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PartThumbnail(part: part),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(part.name, style: AppTypography.cardHeading),
                      Text(part.vehicle, style: AppTypography.supporting),
                      const SizedBox(height: 6),
                      Text(
                        price,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (canBuy) ...[
                        const SizedBox(height: 8),
                        inCart
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.savedPartsInCart,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              )
                            : OutlinedButton.icon(
                                onPressed: onAddToCart,
                                icon: const Icon(
                                  Icons.add_shopping_cart_rounded,
                                  size: 18,
                                ),
                                label: Text(l10n.partAddToCart),
                              ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.partRemoveFromFavourites,
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
