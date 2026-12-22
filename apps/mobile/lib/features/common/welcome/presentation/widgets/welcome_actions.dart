import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../../shared/widgets/buttons/app_secondary_button.dart';

class WelcomeActions extends StatelessWidget {
  const WelcomeActions({
    super.key,
    required this.onLogin,
    required this.onRegister,
    required this.onBrowseGuest,
  });

  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onBrowseGuest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        // ==========================================
        // Login Button
        // ==========================================

        AppPrimaryButton(
          text: l10n.login,

          icon: Icons.login_rounded,

          width: double.infinity,

          height: 54,

          onPressed: onLogin,
        ),

        const SizedBox(height: 10),

        // ==========================================
        // Registration Button
        // ==========================================
        AppSecondaryButton(
          text: l10n.welcomeCreateAccount,

          icon: Icons.person_add_alt_1_rounded,

          height: 54,

          onPressed: onRegister,
        ),

        const SizedBox(height: 10),

        // ==========================================
        // Browse as Guest Button
        // ==========================================
        SizedBox(
          width: double.infinity,

          height: 54,

          child: TextButton(
            onPressed: onBrowseGuest,

            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,

              backgroundColor: AppColors.lavender,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                const Icon(
                  Icons.explore_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),

                const SizedBox(width: 10),

                Flexible(
                  child: Text(
                    l10n.browseAsGuest,

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
