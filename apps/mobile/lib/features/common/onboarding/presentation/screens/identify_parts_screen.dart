import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

import '../widgets/onboarding_page_layout.dart';

class IdentifyPartsScreen extends StatelessWidget {
  const IdentifyPartsScreen({
    super.key,
    required this.onNext,
    required this.onSkip,
  });

  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return OnboardingPageLayout(
      currentIndex: 0,

      title: l10n.onboardingIdentifyTitle,

      description: l10n.onboardingIdentifyDescription,

      illustration: Image.asset(
        AppAssets.onboardingIdentifyParts,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: l10n.onboardingIdentifyImageLabel,

        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(
              Icons.document_scanner_outlined,
              size: 100,
              color: AppColors.secondary,
            ),
          );
        },
      ),

      onNext: onNext,
      onSkip: onSkip,
    );
  }
}
