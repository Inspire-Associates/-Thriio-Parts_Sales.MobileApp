import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/storage/onboarding_preferences.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../../../seller/registration/presentation/providers/seller_providers.dart';

import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/backgrounds/brand_wave_background.dart';
import '../../../../../shared/widgets/feedback/animated_loading_dots.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.duration = AppConstants.splashDuration});

  final Duration duration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _initializeApplication();
  }

  void _initializeApplication() {
    // Starts restoring the saved session while the splash shows.
    ref.read(currentUserProvider);

    _navigationTimer = Timer(widget.duration, () => unawaited(_goNext()));
  }

  Future<void> _goNext() async {
    if (!mounted) return;

    // First launch: show onboarding.
    // Returning user: their home, the seller dashboard once verified.
    final bool hasSeenOnboarding = OnboardingPreferences.instance.isCompleted;
    if (hasSeenOnboarding) await refreshSellerStatus(ref);
    if (!mounted) return;

    context.go(
      hasSeenOnboarding
          ? AppRoutes.homeFor(ref.read(currentUserProvider))
          : AppRoutes.onboarding,
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),

      child: Scaffold(
        backgroundColor: AppColors.primary,

        body: BrandWaveBackground(
          waveHeightFactor: 0.22,

          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double screenWidth = constraints.maxWidth;

                final double screenHeight = constraints.maxHeight;

                final double logoWidth = math.min(screenWidth * 0.76, 420.0);

                final double taglineSize = (screenWidth * 0.044)
                    .clamp(13.0, 20.0)
                    .toDouble();

                final double loadingFontSize = (screenWidth * 0.04)
                    .clamp(14.0, 18.0)
                    .toDouble();

                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: screenHeight),

                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,

                        children: [
                          const Spacer(flex: 5),

                          // =========================
                          // Brand logo and tagline
                          // =========================
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),

                            child: Column(
                              mainAxisSize: MainAxisSize.min,

                              children: [
                                AppLogo(
                                  width: logoWidth,
                                  isDarkBackground: true,
                                ),

                                const SizedBox(height: AppSpacing.md),

                                Text(
                                  AppLocalizations.of(context).appTagline,

                                  textAlign: TextAlign.center,

                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: taglineSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(flex: 3),

                          // =========================
                          // Animated loading section
                          // =========================
                          Semantics(
                            container: true,
                            liveRegion: true,

                            child: Column(
                              mainAxisSize: MainAxisSize.min,

                              children: [
                                const AnimatedLoadingDots(
                                  dotSize: 14,
                                  spacing: 9,
                                ),

                                const SizedBox(height: AppSpacing.sm),

                                Text(
                                  AppLocalizations.of(context).appLoading,

                                  textAlign: TextAlign.center,

                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: loadingFontSize,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(flex: 4),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
