import 'package:flutter/material.dart';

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
    return OnboardingPageLayout(
      currentIndex: 1,

      title: 'Find the Right Parts',

      description:
          'Search from a wide range of quality parts '
          'from verified sellers and garages.',

      illustration: const AlternatorIllustration(),

      onNext: onNext,
      onSkip: onSkip,
    );
  }
}
