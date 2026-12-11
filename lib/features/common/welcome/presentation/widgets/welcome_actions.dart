import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../../shared/widgets/buttons/app_secondary_button.dart';

class WelcomeActions extends StatelessWidget {
  const WelcomeActions({
    super.key,
    required this.isFrench,
    required this.onLogin,
    required this.onRegister,
    required this.onBrowseGuest,
  });

  final bool isFrench;

  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onBrowseGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ==========================================
        // Login
        // ==========================================

        AppPrimaryButton(
          text: isFrench ? 'Se connecter' : 'Log In',

          icon: Icons.login_rounded,

          width: double.infinity,

          height: 56,

          onPressed: onLogin,
        ),

        const SizedBox(height: 14),

        // ==========================================
        // Create Account
        // ==========================================
        AppSecondaryButton(
          text: isFrench ? 'Créer un compte' : 'Create an Account',

          icon: Icons.person_add_alt_1_rounded,

          height: 56,

          onPressed: onRegister,
        ),

        const SizedBox(height: 14),

        // ==========================================
        // Browse as Guest
        // ==========================================
        SizedBox(
          width: double.infinity,
          height: 56,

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
                  size: 25,
                ),

                const SizedBox(width: 12),

                Flexible(
                  child: Text(
                    isFrench ? 'Continuer en invité' : 'Browse as Guest',

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primary,
                  size: 23,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
