import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../buyer/vehicle_selection/application/my_vehicles_controller.dart';

/// Lavender card: "Select Your Vehicle", or the chosen vehicle with
/// "Change".
class SelectVehicleCard extends ConsumerWidget {
  const SelectVehicleCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vehicle = ref.watch(myVehiclesProvider.select((v) => v.selected));

    return Material(
      color: AppColors.lavender,

      borderRadius: BorderRadius.circular(AppRadius.xl),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(AppRadius.xl),

        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md - 2,
          ),

          child: Row(
            children: [
              const Icon(
                Icons.directions_car_filled_rounded,
                color: AppColors.secondary,
                size: 34,
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      vehicle == null
                          ? l10n.homeSelectVehicleTitle
                          : '${vehicle.name} ${vehicle.variant}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      vehicle == null
                          ? l10n.homeSelectVehicleSubtitle
                          : '${vehicle.year} • ${vehicle.engineLabel(l10n)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              if (vehicle != null)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    l10n.vehicleChange,
                    style: const TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mint card: "Request a Part" with a dark teal button.
class RequestPartCard extends StatelessWidget {
  const RequestPartCard({super.key, required this.onCreateRequest});

  final VoidCallback onCreateRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Icon(
                Icons.send_rounded,
                color: AppColors.darkTeal,
                size: 30,
              ),

              const SizedBox(width: AppSpacing.sm + 4),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      l10n.homeRequestPartTitle,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      l10n.homeRequestPartSubtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm + 4),

          Align(
            alignment: Alignment.centerRight,

            child: FilledButton.icon(
              onPressed: onCreateRequest,

              iconAlignment: IconAlignment.end,

              icon: const Icon(Icons.arrow_forward_rounded, size: 20),

              label: Text(l10n.homeCreateRequest),

              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkTeal,
                foregroundColor: AppColors.white,
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md + 2,
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
