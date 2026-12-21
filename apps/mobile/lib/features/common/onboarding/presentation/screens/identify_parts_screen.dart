import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/theme/app_colors.dart';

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
    return OnboardingPageLayout(
      currentIndex: 0,

      title: 'Identify Parts with AI',

      description:
          'Take a photo, let our AI identify the part, '
          'check compatibility and get a price estimate.',

      illustration: Image.asset(
        AppAssets.onboardingIdentifyParts,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'AI scanning and identifying a vehicle alternator',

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
