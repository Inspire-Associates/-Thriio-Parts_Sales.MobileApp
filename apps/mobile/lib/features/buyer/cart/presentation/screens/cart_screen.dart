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
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../../../marketplace/home/data/home_sample_data.dart';
import '../../application/cart_controller.dart';

/// A cart line with its part, for screens that show the cart.
typedef CartLine = ({PartSummary part, int quantity});

/// The cart's parts that still exist, in the order they were added.
List<CartLine> cartLines(Map<String, int> cart) => [
  for (final entry in cart.entries)
    if (HomeSampleData.featuredParts.where((p) => p.id == entry.key).firstOrNull
        case final part?)
      (part: part, quantity: entry.value),
];

int cartTotalCents(List<CartLine> lines) => lines.fold(
  0,
  (total, line) => total + line.part.priceInCents * line.quantity,
);

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final lines = cartLines(ref.watch(cartProvider));
    final isSeller = ref.watch(
      currentUserProvider.select((user) => user?.role == 'SELLER'),
    );
    final isGuest = ref.watch(
      currentUserProvider.select((user) => user == null),
    );

    String price(int cents) =>
        PriceFormatter.format(priceInCents: cents, languageCode: language);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.cartTitle)),
      body: SafeArea(
        child: lines.isEmpty
            ? _EmptyCart(onShop: () => context.go(AppRoutes.buyerHome))
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final line in lines)
                        _CartLineTile(
                          line: line,
                          price: price,
                          onQuantity: (quantity) => ref
                              .read(cartProvider.notifier)
                              .setQuantity(line.part.id, quantity),
                          onRemove: () => ref
                              .read(cartProvider.notifier)
                              .remove(line.part.id),
                        ),
                      const SizedBox(height: 8),
                      _TotalRow(
                        label: l10n.cartSubtotal,
                        value: price(cartTotalCents(lines)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.cartPaymentLater,
                        style: AppTypography.supporting,
                      ),
                      if (isGuest) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.cartGuestNote,
                          style: AppTypography.supporting,
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (isSeller)
                        Text(
                          l10n.cartSellerNotAllowed,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error),
                        )
                      else
                        AppPrimaryButton(
                          text: l10n.cartCheckout,
                          icon: Icons.lock_outline_rounded,
                          width: double.infinity,
                          onPressed: () => context.push(AppRoutes.checkout),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onShop});

  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: AppColors.secondary,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.cartEmpty,
              textAlign: TextAlign.center,
              style: AppTypography.cardHeading,
            ),
            const SizedBox(height: 18),
            OutlinedButton(onPressed: onShop, child: Text(l10n.cartBrowse)),
          ],
        ),
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.line,
    required this.price,
    required this.onQuantity,
    required this.onRemove,
  });

  final CartLine line;
  final String Function(int cents) price;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final part = line.part;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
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
                  price(part.priceInCents),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _QuantityButton(
                      icon: Icons.remove_rounded,
                      tooltip: l10n.cartDecrease,
                      onPressed: line.quantity > 1
                          ? () => onQuantity(line.quantity - 1)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${line.quantity}',
                        semanticsLabel: l10n.cartQuantity(line.quantity),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _QuantityButton(
                      icon: Icons.add_rounded,
                      tooltip: l10n.cartIncrease,
                      onPressed: line.quantity < CartController.maxQuantity
                          ? () => onQuantity(line.quantity + 1)
                          : null,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.cartRemove,
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      padding: EdgeInsets.zero,
    );
  }
}

/// Square picture of a part, or its icon.
class PartThumbnail extends StatelessWidget {
  const PartThumbnail({super.key, required this.part, this.size = 72});

  final PartSummary part;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(part.icon, color: AppColors.secondary, size: size * 0.45);
    final image = part.imageAsset;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: image == null
          ? icon
          : Image.asset(
              image,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => icon,
            ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.sectionHeading)),
        Text(value, style: AppTypography.sectionHeading),
      ],
    );
  }
}
