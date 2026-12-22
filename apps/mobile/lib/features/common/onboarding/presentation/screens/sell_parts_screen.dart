import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

import '../widgets/onboarding_page_layout.dart';

class SellPartsScreen extends StatelessWidget {
  const SellPartsScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return OnboardingPageLayout(
      currentIndex: 2,

      isLastPage: true,

      title: l10n.onboardingSellTitle,

      description: l10n.onboardingSellDescription,

      illustration: Image.asset(
        AppAssets.onboardingSellParts,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: l10n.onboardingSellImageLabel,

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
