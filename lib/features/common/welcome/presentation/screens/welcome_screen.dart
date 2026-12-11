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
import '../widgets/welcome_features.dart';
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
                // ====================================
                // Background
                // ====================================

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

                // ====================================
                // Bottom Brand Waves
                // ====================================
                const Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,

                  child: LightBrandWave(height: 90),
                ),

                // ====================================
                // Main Screen Content
                // ====================================
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double contentWidth = math.min(
                        constraints.maxWidth,
                        500.0,
                      );

                      final double headingSize = (contentWidth * 0.079)
                          .clamp(24.0, 35.0)
                          .toDouble();

                      final double descriptionSize = (contentWidth * 0.039)
                          .clamp(14.0, 17.0)
                          .toDouble();

                      final double logoWidth = math.min(
                        contentWidth * 0.49,
                        225.0,
                      );

                      return Center(
                        child: SizedBox(
                          width: contentWidth,

                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),

                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),

                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 82,
                                ),

                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,

                                  children: [
                                    // ===================
                                    // Language Selector
                                    // ===================

                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 22,
                                      ),

                                      child: Align(
                                        alignment: Alignment.centerRight,

                                        child: LanguageSelector(),
                                      ),
                                    ),

                                    // ===================
                                    // Brand Logo
                                    // ===================
                                    const SizedBox(height: 10),

                                    AppLogo(
                                      width: logoWidth,

                                      isDarkBackground: false,
                                    ),

                                    const SizedBox(height: 24),

                                    // ===================
                                    // Brand Tagline
                                    // ===================
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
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

                                    const SizedBox(height: 15),

                                    // ===================
                                    // Description
                                    // ===================
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 28,
                                      ),

                                      child: Text(
                                        isFrench
                                            ? 'Trouvez des pièces automobiles de qualité, vendez en toute confiance et échangez avec des experts de confiance.'
                                            : 'Find quality automotive parts, sell with confidence, and connect with trusted experts.',

                                        textAlign: TextAlign.center,

                                        style: TextStyle(
                                          fontSize: descriptionSize,

                                          fontWeight: FontWeight.w500,

                                          height: 1.45,

                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    // ===================
                                    // Automotive Hero
                                    // ===================
                                    const WelcomeHero(),

                                    const SizedBox(height: 6),

                                    // ===================
                                    // Feature Highlights
                                    // ===================
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),

                                      child: WelcomeFeatures(
                                        isFrench: isFrench,
                                      ),
                                    ),

                                    const SizedBox(height: 28),

                                    // ===================
                                    // Action Buttons
                                    // ===================
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                      ),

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
                                    ),

                                    const SizedBox(height: 26),
                                  ],
                                ),
                              ),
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
