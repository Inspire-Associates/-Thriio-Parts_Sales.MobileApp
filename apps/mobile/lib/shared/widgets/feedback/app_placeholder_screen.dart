import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../branding/app_logo.dart';
import '../buttons/app_primary_button.dart';

class AppPlaceholderScreen extends StatelessWidget {
  const AppPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.showHomeButton = true,
  });

  final String title;
  final IconData icon;

  /// Hidden on bottom-navigation tabs, where Home is already one tap away.
  final bool showHomeButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.white,

      appBar: AppBar(
        backgroundColor: AppColors.white,

        foregroundColor: AppColors.primary,

        elevation: 0,

        title: Text(title),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                const AppLogo(width: 200),

                const SizedBox(height: 32),

                Icon(icon, size: 72, color: AppColors.secondary),

                const SizedBox(height: 24),

                Text(
                  title,

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  l10n.placeholderBody,

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),

                if (showHomeButton) ...[
                  const SizedBox(height: 30),

                  AppPrimaryButton(
                    text: l10n.backToHome,

                    width: double.infinity,

                    onPressed: () {
                      context.go(AppRoutes.buyerHome);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
