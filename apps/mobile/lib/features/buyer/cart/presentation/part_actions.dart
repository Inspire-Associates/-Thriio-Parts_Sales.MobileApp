import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/part_summary.dart';
import '../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../saved_parts/application/saved_parts_controller.dart';
import '../application/cart_controller.dart';

/// Whether the cart is offered: to guests and buyers, not to sellers.
final cartAvailableProvider = Provider<bool>(
  (ref) =>
      ref.watch(currentUserProvider.select((user) => user?.role)) != 'SELLER',
);

/// Adds [part] to the cart, guests included, and offers to open it. A
/// seller account is told it can't buy.
void addPartToCart(BuildContext context, WidgetRef ref, PartSummary part) {
  final l10n = AppLocalizations.of(context);

  if (!ref.read(cartAvailableProvider)) {
    showAuthSnackBar(context, l10n.cartSellerNotAllowed);
    return;
  }

  ref.read(cartProvider.notifier).add(part.id);
  _showPartSnackBar(
    context,
    message: l10n.partAddedToCart(part.name),
    actionLabel: l10n.cartView,
    route: AppRoutes.cart,
  );
}

/// Saves [part] to favourites, or removes it, and offers to open them.
void toggleSavedPart(BuildContext context, WidgetRef ref, PartSummary part) {
  final l10n = AppLocalizations.of(context);
  final saved = ref.read(savedPartsProvider.notifier).toggle(part.id);

  _showPartSnackBar(
    context,
    message: saved ? l10n.partSaved(part.name) : l10n.partUnsaved(part.name),
    actionLabel: saved ? l10n.savedPartsView : null,
    route: AppRoutes.savedParts,
  );
}

void _showPartSnackBar(
  BuildContext context, {
  required String message,
  required String? actionLabel,
  required String route,
}) {
  // The snack bar outlives this screen's context, so keep the router.
  final router = GoRouter.maybeOf(context);

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 5),
        // With a button, Flutter keeps the message until it is tapped
        // unless told otherwise.
        persist: false,
        action: actionLabel == null || router == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: () => router.push(route),
              ),
      ),
    );
}
