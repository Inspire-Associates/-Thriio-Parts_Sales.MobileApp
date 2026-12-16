import 'package:flutter/material.dart';

import '../../../../../core/constants/auth_assets.dart';
import '../../../../../core/theme/app_colors.dart';

/// Decorative, text-free artwork. No brake components or tyres are featured.
class LoginPartsHero extends StatelessWidget {
  const LoginPartsHero({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = (constraints.maxWidth * 0.49)
              .clamp(120.0, 235.0)
              .toDouble();
          return SizedBox(
            height: height,
            width: double.infinity,
            child: Image.asset(
              AuthAssets.loginHero,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.directions_car_rounded,
                  size: 70,
                  color: AppColors.secondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
