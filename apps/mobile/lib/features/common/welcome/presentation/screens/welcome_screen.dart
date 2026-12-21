import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/localization/app_language_controller.dart';
import '../../../../../core/theme/app_colors.dart';

import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';
import '../../../../../shared/widgets/backgrounds/light_brand_wave.dart';

import '../widgets/welcome_hero.dart';
import '../widgets/welcome_actions.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageController = AppLanguageController.instance;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),

      child: Scaffold(
        backgroundColor: AppColors.white,

        body: ListenableBuilder(
          listenable: languageController,

          builder: (context, child) {
            final bool isFrench = languageController.isFrench;

            return Stack(
              children: [
                // ==========================================
                // Background
                // ==========================================

                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.lavender,
                          AppColors.white,
                          AppColors.white,
                        ],
                        stops: [0.0, 0.25, 1.0],
                      ),
                    ),
                  ),
                ),

                // ==========================================
                // Bottom Decorative Waves
                // ==========================================
                const Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: LightBrandWave(height: 48),
                ),

                // ==========================================
                // Main Screen Content
                // ==========================================
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double contentWidth = math.min(
                        constraints.maxWidth,
                        500.0,
                      );

                      final double screenHeight = constraints.maxHeight;

                      final bool isCompact = screenHeight < 700;

                      final bool useScrollableLayout =
                          screenHeight < 480 ||
                          MediaQuery.textScalerOf(context).scale(1) > 1.5;

                      final double headingSize =
                          (contentWidth * (isCompact ? 0.068 : 0.078))
                              .clamp(22.0, 35.0)
                              .toDouble();

                      final double descriptionSize = (contentWidth * 0.037)
                          .clamp(13.0, 16.0)
                          .toDouble();

                      final double logoWidth = math.min(
                        contentWidth * (isCompact ? 0.44 : 0.49),
                        220.0,
                      );

                      final actions = Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),

                        child: WelcomeActions(
                          isFrench: isFrench,

                          onLogin: () {
                            context.push(AppRoutes.login);
                          },

                          onRegister: () {
                            context.push(AppRoutes.register);
                          },

                          onBrowseGuest: () {
                            context.go(AppRoutes.buyerHome);
                          },
                        ),
                      );

                      // Shared branding and hero content
                      Widget buildBrandContent(double heroHeight) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ==============================
                            // Language Selector
                            // ==============================

                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 22),

                              child: Align(
                                alignment: Alignment.centerRight,
                                child: LanguageSelector(),
                              ),
                            ),

                            SizedBox(height: isCompact ? 4 : 10),

                            // ==============================
                            // Original SVG Logo
                            // ==============================
                            AppLogo(width: logoWidth, isDarkBackground: false),

                            SizedBox(height: isCompact ? 12 : 20),

                            // ==============================
                            // Brand Tagline
                            // ==============================
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),

                              child: Column(
                                children: [
                                  Text(
                                    isFrench
                                        ? 'Les bonnes pièces.'
                                        : 'Right Parts.',

                                    textAlign: TextAlign.center,

                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: headingSize,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                      letterSpacing: -0.7,
                                      height: 1.15,
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  Text(
                                    isFrench
                                        ? 'Des connexions plus intelligentes.'
                                        : 'Smarter Connections.',

                                    textAlign: TextAlign.center,

                                    style: TextStyle(
                                      color: AppColors.darkTeal,
                                      fontSize: headingSize,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                      letterSpacing: -0.7,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: isCompact ? 10 : 14),

                            // ==============================
                            // Description
                            // ==============================
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),

                              child: Text(
                                isFrench
                                    ? 'Trouvez des pièces automobiles de qualité, vendez en toute confiance et échangez avec des experts de confiance.'
                                    : 'Find quality automotive parts, sell with confidence, and connect with trusted experts.',

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  fontSize: descriptionSize,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),

                            SizedBox(height: isCompact ? 8 : 16),

                            // ==============================
                            // Automotive Hero Image
                            // ==============================
                            WelcomeHero(height: heroHeight),
                          ],
                        );
                      }

                      return Center(
                        child: SizedBox(
                          width: contentWidth,

                          child: Padding(
                            padding: EdgeInsets.only(
                              top: 4,
                              bottom: isCompact ? 32 : 48,
                            ),

                            // Accessibility fallback for
                            // very small screens and large text.
                            child: useScrollableLayout
                                ? SingleChildScrollView(
                                    physics: const ClampingScrollPhysics(),

                                    child: Column(
                                      children: [
                                        buildBrandContent(150),

                                        const SizedBox(height: 16),

                                        actions,

                                        const SizedBox(height: 16),
                                      ],
                                    ),
                                  )
                                // Standard mobile layout
                                : Column(
                                    children: [
                                      Expanded(
                                        child: LayoutBuilder(
                                          builder: (context, contentConstraints) {
                                            final double heroHeight =
                                                (contentConstraints.maxHeight -
                                                        (isFrench ? 275 : 230))
                                                    .clamp(80.0, 300.0)
                                                    .toDouble();

                                            return Center(
                                              child: SingleChildScrollView(
                                                physics:
                                                    const ClampingScrollPhysics(),

                                                child: buildBrandContent(
                                                  heroHeight,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),

                                      SizedBox(height: isCompact ? 10 : 18),

                                      // =====================
                                      // Fixed Action Buttons
                                      // =====================
                                      actions,

                                      const SizedBox(height: 8),
                                    ],
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
