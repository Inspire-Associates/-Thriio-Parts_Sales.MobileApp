import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../marketplace/home/presentation/widgets/home_header.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/part_actions.dart';
import '../../application/my_vehicles_controller.dart';
import '../../data/vehicle_data.dart';
import '../widgets/vehicle_picture.dart';
import 'vehicle_selection_screen.dart';

/// My Vehicles: the buyer's saved vehicles. The default one (teal, with a
/// star) is the one parts are shown for. Each card has a menu to set it as
/// default, edit it or remove it, and a button to search parts for it.
///
/// Opened from the Account tab and from "Manage Vehicles" on Vehicle
/// Selection, inside the bottom navigation, so it has no bar of its own.
class MyVehiclesScreen extends ConsumerWidget {
  const MyVehiclesScreen({super.key});

  static const double _maxContentWidth = 720;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vehicles = ref.watch(myVehiclesProvider);
    final showCart = ref.watch(cartAvailableProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              children: [
                // Back, logo, notifications and cart: as on Vehicle Selection.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      HeaderIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AppLogo(width: 120),
                          ),
                        ),
                      ),
                      HeaderIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: l10n.notifications,
                        onPressed: () => context.push(AppRoutes.notifications),
                      ),
                      if (showCart) ...[
                        const SizedBox(width: 8),
                        HeaderIconButton(
                          icon: Icons.shopping_cart_outlined,
                          tooltip: cartCount == 0
                              ? l10n.cart
                              : l10n.cartWithCount(cartCount),
                          onPressed: () => context.push(AppRoutes.cart),
                          badge: cartCount > 0
                              ? HeaderCountBadge(cartCount)
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      const _Hero(),
                      const SizedBox(height: 16),
                      _AddButton(
                        onPressed: () => open(const VehicleSelectionScreen()),
                      ),
                      const SizedBox(height: 18),
                      if (vehicles.saved.isEmpty)
                        const _EmptyCard()
                      else
                        for (final vehicle in vehicles.saved)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _VehicleCard(
                              vehicle: vehicle,
                              isDefault: vehicle.id == vehicles.selectedId,
                              onSearch: () => _search(context, ref, vehicle),
                              onSetDefault: () => ref
                                  .read(myVehiclesProvider.notifier)
                                  .select(vehicle),
                              onEdit: () => open(
                                VehicleSelectionScreen(editing: vehicle),
                              ),
                              onRemove: () => _remove(context, ref, vehicle),
                            ),
                          ),
                      const SizedBox(height: 4),
                      const _WhyCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Makes [vehicle] the default one and opens the parts search for it.
  /// The search filters by vehicle; fitment is never guaranteed by this.
  static void _search(BuildContext context, WidgetRef ref, Vehicle vehicle) {
    ref.read(myVehiclesProvider.notifier).select(vehicle);
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(AppRoutes.buyerSearch);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  static Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    Vehicle vehicle,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.myVehiclesRemoveConfirm),
        content: Text('${vehicle.name} ${vehicle.variant}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(MaterialLocalizations.of(dialog).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.vehicleRemove),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(myVehiclesProvider.notifier).remove(vehicle.id);
    }
  }
}

/// Teal car, title and subtitle, and the hero picture on the right.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final pictureWidth = constraints.maxWidth * 0.40;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Level with the title, as in the design.
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.directions_car_outlined,
                color: AppColors.accent,
                size: 40,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    // One line, shrinking a little for longer languages.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.myVehiclesTitle,
                        maxLines: 1,
                        style: AppTypography.pageHeading.copyWith(
                          fontSize: 26,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.myVehiclesSubtitle,
                    style: AppTypography.supporting.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: pictureWidth,
              child: VehiclePicture(
                name: 'vehicle_hero',
                // The picture's own proportions (450 × 196).
                height: pictureWidth * 196 / 450,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        textStyle: AppTypography.button.copyWith(fontSize: 17),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_circle_outline_rounded, size: 26),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              AppLocalizations.of(context).myVehiclesAdd,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// One saved vehicle: picture on the left (with the Default badge), name,
/// menu, year / engine / variant, and "Compatible Search".
class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.isDefault,
    required this.onSearch,
    required this.onSetDefault,
    required this.onEdit,
    required this.onRemove,
  });

  final Vehicle vehicle;
  final bool isDefault;
  final VoidCallback onSearch;
  final VoidCallback onSetDefault;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      container: true,
      selected: isDefault,
      child: Container(
        decoration: BoxDecoration(
          color: isDefault ? const Color(0xFFF0FBF9) : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDefault ? AppColors.accent : const Color(0xFFE8E8F4),
            width: isDefault ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pictureWidth = constraints.maxWidth * 0.36;

            return Row(
              children: [
                SizedBox(
                  width: pictureWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDefault)
                        _DefaultBadge(label: l10n.myVehiclesDefault)
                      else
                        const SizedBox(height: 10),
                      const SizedBox(height: 6),
                      VehiclePicture(
                        name: vehicle.largeImage ?? vehicle.image,
                        height: pictureWidth / 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              vehicle.name,
                              style: AppTypography.cardHeading.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          _Menu(
                            isDefault: isDefault,
                            onSetDefault: onSetDefault,
                            onEdit: onEdit,
                            onRemove: onRemove,
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _Detail(
                            icon: Icons.calendar_month_outlined,
                            text: vehicle.year,
                          ),
                          _Detail(
                            icon: Icons.settings_outlined,
                            text: vehicle.engineLabel(l10n),
                          ),
                          _Detail(
                            icon: Icons.layers_outlined,
                            text: vehicle.variant,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _SearchButton(onPressed: onSearch),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DefaultBadge extends StatelessWidget {
  const _DefaultBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.darkTeal,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 15, color: AppColors.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.navigation.copyWith(
                fontSize: 12.5,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: AppTypography.supporting.copyWith(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.check_circle_rounded, size: 19),
      label: Text(AppLocalizations.of(context).myVehiclesSearch),
      style: TextButton.styleFrom(
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.darkTeal,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: const StadiumBorder(),
        textStyle: AppTypography.navigation.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

enum _Action { setDefault, edit, remove }

class _Menu extends StatelessWidget {
  const _Menu({
    required this.isDefault,
    required this.onSetDefault,
    required this.onEdit,
    required this.onRemove,
  });

  final bool isDefault;
  final VoidCallback onSetDefault;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    PopupMenuItem<_Action> item(
      _Action value,
      IconData icon,
      String text, {
      Color color = AppColors.primary,
    }) => PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Flexible(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );

    return PopupMenuButton<_Action>(
      tooltip: l10n.myVehiclesOptions,
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.primary),
      color: AppColors.white,
      surfaceTintColor: AppColors.white,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (action) => switch (action) {
        _Action.setDefault => onSetDefault(),
        _Action.edit => onEdit(),
        _Action.remove => onRemove(),
      },
      itemBuilder: (_) => [
        if (!isDefault)
          item(
            _Action.setDefault,
            Icons.star_outline_rounded,
            l10n.myVehiclesSetDefault,
          ),
        item(_Action.edit, Icons.edit_outlined, l10n.vehicleEdit),
        item(
          _Action.remove,
          Icons.delete_outline_rounded,
          l10n.vehicleRemove,
          color: AppColors.error,
        ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E8F4)),
      ),
      child: Text(
        AppLocalizations.of(context).myVehiclesEmpty,
        textAlign: TextAlign.center,
        style: AppTypography.supporting.copyWith(height: 1.4),
      ),
    );
  }
}

/// "Why add your vehicle?" with the car-and-magnifier illustration.
class _WhyCard extends StatelessWidget {
  const _WhyCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_outlined,
            color: AppColors.secondary,
            size: 38,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.myVehiclesWhyTitle,
                  style: AppTypography.cardHeading.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.myVehiclesWhyBody,
                  style: AppTypography.supporting.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            width: 92,
            // Its light background fades into the card.
            child: VehiclePicture(
              name: 'vehicle_benefits',
              height: 92 * 130 / 210,
            ),
          ),
        ],
      ),
    );
  }
}
