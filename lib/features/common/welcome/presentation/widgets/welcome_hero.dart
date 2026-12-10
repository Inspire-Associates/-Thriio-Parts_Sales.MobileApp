import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/theme/app_colors.dart';

class WelcomeHero extends StatelessWidget {
  const WelcomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 1.82,

        child: Image.asset(
          AppAssets.welcomeHero,

          width: double.infinity,

          fit: BoxFit.contain,

          filterQuality: FilterQuality.high,

          semanticLabel: 'Automotive parts and a blue vehicle',

          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(24),
              ),

              child: const Center(
                child: Icon(
                  Icons.directions_car_filled_outlined,
                  color: AppColors.secondary,
                  size: 100,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
