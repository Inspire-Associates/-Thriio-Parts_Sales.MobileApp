import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

class WelcomeHero extends StatelessWidget {
  const WelcomeHero({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      AppAssets.welcomeHero,

      width: double.infinity,

      fit: BoxFit.contain,

      filterQuality: FilterQuality.high,

      semanticLabel: AppLocalizations.of(context).welcomeHeroImageLabel,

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
              size: 64,
            ),
          ),
        );
      },
    );

    return RepaintBoundary(
      child: height != null
          ? SizedBox(width: double.infinity, height: height, child: image)
          : AspectRatio(aspectRatio: 1.82, child: image),
    );
  }
}
