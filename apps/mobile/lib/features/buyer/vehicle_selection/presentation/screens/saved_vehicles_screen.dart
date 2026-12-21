import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/account/presentation/screens/details/account_empty_screen.dart';
import '../../application/my_vehicles_controller.dart';
import '../../data/vehicle_data.dart';
import '../widgets/vehicle_picture.dart';
import 'vehicle_selection_screen.dart';

/// Saved vehicles: pick the main one, remove one, or add another.
class SavedVehiclesScreen extends ConsumerWidget {
  const SavedVehiclesScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vehicles = ref.watch(myVehiclesProvider);
    final controller = ref.read(myVehiclesProvider.notifier);

    void addVehicle() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VehicleSelectionScreen()),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: vehicles.saved.isEmpty
                ? ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      AccountEmptyState(
                        icon: Icons.directions_car_outlined,
                        message: l10n.accountEmptyVehicles,
                      ),
                      Center(child: _AddButton(onPressed: addVehicle)),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        l10n.vehicleTapToUse,
                        style: AppTypography.supporting,
                      ),
                      const SizedBox(height: 12),
                      for (final vehicle in vehicles.saved)
                        _VehicleTile(
                          vehicle: vehicle,
                          isMain: vehicle.id == vehicles.selectedId,
                          onTap: () => controller.select(vehicle),
                          onRemove: () => controller.remove(vehicle.id),
                        ),
                      const SizedBox(height: 8),
                      Center(child: _AddButton(onPressed: addVehicle)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: Text(AppLocalizations.of(context).vehicleAdd),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _VehicleTile extends StatelessWidget {
  const _VehicleTile({
    required this.vehicle,
    required this.isMain,
    required this.onTap,
    required this.onRemove,
  });

  final Vehicle vehicle;
  final bool isMain;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: isMain,
        child: Material(
          color: isMain ? AppColors.mint : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            side: BorderSide(
              color: isMain ? AppColors.accent : AppColors.border,
              width: isMain ? 1.6 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: VehiclePicture(name: vehicle.image, height: 52),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehicle.name} ${vehicle.variant}',
                          style: AppTypography.cardHeading,
                        ),
                        Text(
                          '${vehicle.year} • ${vehicle.engineLabel(l10n)}',
                          style: AppTypography.supporting,
                        ),
                        if (isMain) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: AppColors.darkTeal,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.vehicleMain,
                                  style: AppTypography.navigation.copyWith(
                                    fontSize: 12.5,
                                    color: AppColors.darkTeal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.vehicleRemove,
                    onPressed: onRemove,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
