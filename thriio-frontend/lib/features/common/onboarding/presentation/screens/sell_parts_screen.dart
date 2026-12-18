import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/theme/app_colors.dart';

import '../widgets/onboarding_page_layout.dart';

class SellPartsScreen extends StatelessWidget {
  const SellPartsScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return OnboardingPageLayout(
      currentIndex: 2,

      isLastPage: true,

      title: 'Sell with Confidence',

      description:
          'List your spare parts, manage your inventory '
          'and reach more buyers easily.',

      illustration: Image.asset(
        AppAssets.onboardingSellParts,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Automotive seller standing outside a garage',

        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(
              Icons.storefront_outlined,
              size: 110,
              color: AppColors.secondary,
            ),
          );
        },
      ),

      onNext: onGetStarted,
      onSkip: onGetStarted,
    );
  }
}
