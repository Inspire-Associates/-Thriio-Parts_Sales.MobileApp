import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../marketplace/home/presentation/widgets/home_header.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/part_actions.dart';
import '../../application/my_vehicles_controller.dart';
import '../../data/vehicle_data.dart';
import '../widgets/vehicle_picture.dart';
import 'my_vehicles_screen.dart';

/// Make → model → year → engine → variant, then "Find Compatible Parts".
/// The chosen vehicle is saved on the phone and becomes the main one.
///
/// Tapping a saved vehicle loads it into the form to edit it: "Save
/// changes" updates that vehicle in place instead of adding another.
class VehicleSelectionScreen extends ConsumerStatefulWidget {
  const VehicleSelectionScreen({super.key, this.catalog, this.editing});

  /// Defaults to [VehicleCatalog.samples].
  final List<Vehicle>? catalog;

  /// A saved vehicle to edit as soon as the screen opens (from Manage
  /// Vehicles). Saving its changes closes the screen.
  final Vehicle? editing;

  @override
  ConsumerState<VehicleSelectionScreen> createState() =>
      _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState
    extends ConsumerState<VehicleSelectionScreen> {
  static const int _fieldCount = 5;
  static const double _maxContentWidth = 720;

  final List<String?> _values = List.filled(_fieldCount, null);
  final ScrollController _scroll = ScrollController();

  /// The saved vehicle being edited, or null when adding or choosing one.
  Vehicle? _editing;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    final start = editing ?? ref.read(myVehiclesProvider).selected;
    if (start != null) _fill(start);
    _editing = editing;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<Vehicle> get _catalog => {
    for (final vehicle in [
      ...(widget.catalog ?? VehicleCatalog.samples),
      ...ref.read(myVehiclesProvider).saved,
    ])
      vehicle.id: vehicle,
  }.values.toList();

  void _fill(Vehicle vehicle) {
    final fields = vehicle.fields;
    for (var i = 0; i < _fieldCount; i++) {
      _values[i] = fields[i];
    }
  }

  /// The vehicles that match every field above [index].
  Iterable<Vehicle> _matching(int index) => _catalog.where((vehicle) {
    final fields = vehicle.fields;
    for (var i = 0; i < index; i++) {
      if (_values[i] != fields[i]) return false;
    }
    return true;
  });

  List<String> _options(int index) =>
      // Nothing to choose until the field above is chosen.
      index > 0 && _values[index - 1] == null
      ? const []
      : {for (final vehicle in _matching(index)) vehicle.fields[index]}
            .toList();

  Vehicle? get _selected {
    for (final vehicle in _matching(_fieldCount)) {
      return vehicle;
    }
    return null;
  }

  void _change(int index, String? value) => setState(() {
    _values[index] = value;
    // Everything below depends on this choice.
    for (var i = index + 1; i < _fieldCount; i++) {
      _values[i] = null;
    }
    // Only one choice left below: pick it.
    for (var i = index + 1; i < _fieldCount; i++) {
      final options = _options(i);
      if (options.length != 1) break;
      _values[i] = options.single;
    }
  });

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.buyerHome);
    }
  }

  /// A saved vehicle was tapped: load it into the form to edit it.
  void _edit(Vehicle vehicle) {
    setState(() {
      _fill(vehicle);
      _editing = vehicle;
    });
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _cancelEdit() => setState(() => _editing = null);

  void _saveEdit(Vehicle vehicle) {
    final editing = _editing;
    if (editing == null) return;
    ref.read(myVehiclesProvider.notifier).replace(editing.id, vehicle);
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).vehicleUpdated)),
      );
    if (widget.editing != null) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _editing = null);
    }
  }

  void _findParts(Vehicle vehicle) {
    final editing = _editing;
    final vehicles = ref.read(myVehiclesProvider.notifier);
    // While editing, the changes replace the saved vehicle first.
    if (editing != null) vehicles.replace(editing.id, vehicle);
    vehicles.select(vehicle);
    // Parts search will be filtered by the main vehicle.
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(AppRoutes.buyerSearch);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _manageVehicles() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const MyVehiclesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(myVehiclesProvider).saved;
    final selected = _selected;
    final showCart = ref.watch(cartAvailableProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              children: [
                // Back, logo, notifications and cart.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      HeaderIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: _back,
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
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      const _Hero(),
                      const SizedBox(height: 14),
                      _FormCard(
                        children: [
                          if (_editing case final editing?) ...[
                            _EditingBanner(
                              vehicle: editing,
                              onCancel: _cancelEdit,
                            ),
                            const SizedBox(height: 14),
                          ],
                          for (var i = 0; i < _fieldCount; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _VehicleDropdown(
                                index: i,
                                value: _values[i],
                                options: _options(i),
                                labelFor: (value) => _label(l10n, i, value),
                                onChanged: (value) => _change(i, value),
                              ),
                            ),
                          if (selected != null) ...[
                            _SelectedVehicle(vehicle: selected),
                            const SizedBox(height: 14),
                          ],
                          if (_editing case final editing?) ...[
                            _SaveChangesButton(
                              // Nothing to save until a full, different
                              // vehicle is chosen.
                              onPressed:
                                  selected == null || selected.id == editing.id
                                  ? null
                                  : () => _saveEdit(selected),
                            ),
                            const SizedBox(height: 10),
                          ],
                          _FindPartsButton(
                            onPressed: selected == null
                                ? null
                                : () => _findParts(selected),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.vehicleSavedTitle,
                                style: AppTypography.sectionHeading,
                              ),
                            ),
                          ),
                          // Shares the line with the title on large text.
                          Flexible(
                            child: TextButton(
                              onPressed: _manageVehicles,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.darkPurple,
                                minimumSize: const Size(48, 48),
                                textStyle: AppTypography.button.copyWith(
                                  fontSize: 14,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(child: Text(l10n.vehicleManage)),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (saved.isEmpty)
                        Text(
                          l10n.vehicleSavedEmpty,
                          style: AppTypography.supporting,
                        )
                      else
                        _SavedVehiclesRow(
                          vehicles: saved,
                          activeId: selected?.id,
                          editingId: _editing?.id,
                          onTap: _edit,
                        ),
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

  /// The engine value includes the fuel: show it in words.
  String _label(AppLocalizations l10n, int index, String value) {
    if (index != 3) return value;
    for (final vehicle in _catalog) {
      if (vehicle.fields[3] == value) return vehicle.engineLabel(l10n);
    }
    return value;
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final pictureWidth = constraints.maxWidth * 0.36;
        final titleStyle = AppTypography.pageHeading.copyWith(height: 1.15);
        // The title on one line when it fits from 24 down to 19, as in the
        // design; otherwise 19, wrapping between words.
        final titleSize = _oneLineSize(
          context,
          l10n.vehicleTitle,
          titleStyle,
          constraints.maxWidth - 50 - pictureWidth,
        );

        return Row(
          children: [
            const Icon(
              Icons.directions_car_outlined,
              color: AppColors.accent,
              size: 40,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.vehicleTitle,
                      style: titleStyle.copyWith(fontSize: titleSize),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.vehicleSubtitle,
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

double _oneLineSize(
  BuildContext context,
  String text,
  TextStyle style,
  double maxWidth,
) {
  final merged = DefaultTextStyle.of(context).style.merge(style);
  for (var size = 24.0; size > 19; size -= 0.5) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: merged.copyWith(fontSize: size),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    if (width <= maxWidth) return size;
  }
  return 19;
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _VehicleDropdown extends StatelessWidget {
  const _VehicleDropdown({
    required this.index,
    required this.value,
    required this.options,
    required this.labelFor,
    required this.onChanged,
  });

  static const _icons = [
    Icons.directions_car_outlined,
    Icons.directions_car_filled_outlined,
    Icons.calendar_month_outlined,
    Icons.settings_outlined,
    Icons.layers_outlined,
  ];

  final int index;
  final String? value;
  final List<String> options;
  final String Function(String value) labelFor;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = [
      l10n.vehicleMake,
      l10n.vehicleModel,
      l10n.vehicleYear,
      l10n.vehicleEngine,
      l10n.vehicleVariant,
    ][index];
    final current = options.contains(value) ? value : null;
    final enabled = options.isNotEmpty;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border),
          ),
          // The make shows its first letter once chosen.
          child: index == 0 && current != null
              ? ExcludeSemantics(
                  child: Text(
                    current.characters.first.toUpperCase(),
                    textScaler: TextScaler.noScaling,
                    style: AppTypography.pageHeading.copyWith(
                      fontSize: 22,
                      color: AppColors.darkPurple,
                    ),
                  ),
                )
              : Icon(_icons[index], color: AppColors.darkPurple),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: DropdownButtonFormField<String>(
            // Rebuilt when the choices above change.
            key: ValueKey('$index|${options.join('/')}|$current'),
            initialValue: current,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            decoration: InputDecoration(
              labelText: label,
              hintText: enabled ? l10n.vehicleSelect : l10n.vehicleChooseAbove,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              // Floating labels are drawn at 75% of this: 18 shows as 13.5.
              labelStyle: AppTypography.navigation.copyWith(
                fontSize: 18,
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
              floatingLabelStyle: AppTypography.navigation.copyWith(
                fontSize: 18,
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
              filled: true,
              fillColor: enabled
                  ? const Color(0xFFFAFAFC)
                  : const Color(0xFFF3F4F8),
              contentPadding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
              border: border,
              enabledBorder: border,
              disabledBorder: border,
            ),
            items: [
              for (final option in options)
                DropdownMenuItem(
                  value: option,
                  child: Text(
                    labelFor(option),
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
            ],
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ],
    );
  }
}

class _SelectedVehicle extends StatelessWidget {
  const _SelectedVehicle({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.accent,
            child: Icon(Icons.check_rounded, color: AppColors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.vehicleSelected,
                  style: AppTypography.cardHeading.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 2),
                Text(vehicle.summary(l10n), style: AppTypography.supporting),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 104,
            child: VehiclePicture(
              name: vehicle.largeImage ?? vehicle.image,
              height: 60,
            ),
          ),
        ],
      ),
    );
  }
}

class _FindPartsButton extends StatelessWidget {
  const _FindPartsButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: const StadiumBorder(),
        textStyle: AppTypography.button.copyWith(fontSize: 16),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).vehicleFindParts,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.arrow_forward_rounded),
        ],
      ),
    );
  }
}

/// Shown above the fields while a saved vehicle is being edited.
class _EditingBanner extends StatelessWidget {
  const _EditingBanner({required this.vehicle, required this.onCancel});

  final Vehicle vehicle;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.edit_rounded, color: AppColors.darkPurple, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.vehicleEditing('${vehicle.name} ${vehicle.variant}'),
              style: AppTypography.navigation.copyWith(
                color: AppColors.darkPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.vehicleCancelEdit,
            onPressed: onCancel,
            icon: const Icon(Icons.close_rounded, color: AppColors.darkPurple),
          ),
        ],
      ),
    );
  }
}

class _SaveChangesButton extends StatelessWidget {
  const _SaveChangesButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.check_rounded),
      label: Text(AppLocalizations.of(context).vehicleSaveChanges),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkPurple,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(
          color: onPressed == null ? AppColors.border : AppColors.secondary,
          width: 1.4,
        ),
        shape: const StadiumBorder(),
        textStyle: AppTypography.button.copyWith(fontSize: 16),
      ),
    );
  }
}

class _SavedVehiclesRow extends StatelessWidget {
  const _SavedVehiclesRow({
    required this.vehicles,
    required this.activeId,
    required this.editingId,
    required this.onTap,
  });

  final List<Vehicle> vehicles;
  final String? activeId;
  final String? editingId;
  final ValueChanged<Vehicle> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Three across on a phone, scrolling sideways for more.
        final width = ((constraints.maxWidth - 20) / 3).clamp(108.0, 220.0);

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, vehicle) in vehicles.indexed) ...[
                  if (index > 0) const SizedBox(width: 10),
                  SizedBox(
                    width: width,
                    child: SavedVehicleCard(
                      vehicle: vehicle,
                      active: vehicle.id == activeId,
                      editing: vehicle.id == editingId,
                      onTap: () => onTap(vehicle),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A saved vehicle: picture, name and details; teal when it is the one
/// chosen, purple with a pencil while it is being edited.
class SavedVehicleCard extends StatelessWidget {
  const SavedVehicleCard({
    super.key,
    required this.vehicle,
    required this.active,
    required this.onTap,
    this.editing = false,
  });

  final Vehicle vehicle;
  final bool active;
  final bool editing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final borderColor = editing
        ? AppColors.secondary
        : active
        ? AppColors.accent
        : AppColors.border;

    return Semantics(
      selected: active,
      button: true,
      hint: l10n.vehicleTapToEdit,
      child: Material(
        color: editing
            ? AppColors.lavender
            : active
            ? AppColors.mint
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: borderColor,
            width: active || editing ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Center(
                        child: VehiclePicture(name: vehicle.image, height: 56),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Icon(
                        editing
                            ? Icons.edit_rounded
                            : active
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22,
                        color: editing
                            ? AppColors.darkPurple
                            : active
                            ? AppColors.accent
                            : AppColors.border,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  vehicle.name,
                  style: AppTypography.cardHeading.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  vehicle.details,
                  style: AppTypography.supporting.copyWith(
                    fontSize: 12.5,
                    color: active ? AppColors.darkTeal : null,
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
