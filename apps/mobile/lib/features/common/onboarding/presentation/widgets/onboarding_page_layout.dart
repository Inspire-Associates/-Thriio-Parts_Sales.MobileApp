import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';

import '../../../../../l10n/app_localizations.dart';
import 'onboarding_indicator.dart';

class OnboardingPageLayout extends StatelessWidget {
  const OnboardingPageLayout({
    super.key,
    required this.title,
    required this.description,
    required this.illustration,
    required this.currentIndex,
    required this.onNext,
    required this.onSkip,
    this.isLastPage = false,
  });

  final String title;
  final String description;
  final Widget illustration;

  final int currentIndex;

  final VoidCallback onNext;
  final VoidCallback onSkip;

  final bool isLastPage;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double contentWidth = math.min(constraints.maxWidth, 500.0);

            final double illustrationHeight = (constraints.maxHeight * 0.49)
                .clamp(220.0, 460.0)
                .toDouble();

            final double titleSize = (contentWidth * 0.076)
                .clamp(23.0, 30.0)
                .toDouble();

            return Center(
              child: SizedBox(
                width: contentWidth,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Top Skip button
                            SizedBox(
                              height: 44,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: isLastPage
                                    ? const SizedBox.shrink()
                                    : TextButton(
                                        onPressed: onSkip,
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppColors.textSecondary,
                                        ),
                                        child: Text(
                                          AppLocalizations.of(context)
                                              .onboardingSkip,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                              ),
                            ),

                            // Existing SVG logo
                            AppLogo(
                              width: math.min(contentWidth * 0.47, 190.0),
                              isDarkBackground: false,
                            ),

                            const SizedBox(height: 22),

                            // Main illustration
                            SizedBox(
                              width: double.infinity,
                              height: illustrationHeight,
                              child: illustration,
                            ),

                            const SizedBox(height: 22),

                            // Screen heading
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                color: AppColors.textPrimary,
                                fontSize: titleSize,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                                height: 1.15,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Supporting description
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Text(
                                description,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.55,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),

                            const Spacer(),

                            const SizedBox(height: 30),

                            // Page indicators
                            OnboardingIndicator(currentIndex: currentIndex),

                            const SizedBox(height: 32),

                            // Bottom navigation
                            if (isLastPage)
                              AppPrimaryButton(
                                text: AppLocalizations.of(context)
                                    .onboardingGetStarted,
                                icon: Icons.arrow_forward_rounded,
                                width: double.infinity,
                                onPressed: onNext,
                              )
                            else
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: onSkip,
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.textSecondary,
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(48, 48),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .onboardingSkip,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  AppPrimaryButton(
                                    text: AppLocalizations.of(context)
                                        .onboardingNext,
                                    icon: Icons.arrow_forward_rounded,
                                    width: 132,
                                    onPressed: onNext,
                                  ),
                                ],
                              ),

                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
