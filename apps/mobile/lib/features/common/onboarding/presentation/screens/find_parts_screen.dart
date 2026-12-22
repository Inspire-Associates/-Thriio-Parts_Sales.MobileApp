import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../widgets/alternator_illustration.dart';
import '../widgets/onboarding_page_layout.dart';

class FindPartsScreen extends StatelessWidget {
  const FindPartsScreen({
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
      currentIndex: 1,

      title: l10n.onboardingFindTitle,

      description: l10n.onboardingFindDescription,

      illustration: const AlternatorIllustration(),

      onNext: onNext,
      onSkip: onSkip,
    );
  }
}
