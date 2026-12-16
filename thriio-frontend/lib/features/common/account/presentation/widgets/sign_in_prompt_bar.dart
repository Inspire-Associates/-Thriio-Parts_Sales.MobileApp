import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import 'auth_options_sheet.dart';

/// Strip above the bottom navigation that invites a guest to sign in.
class SignInPromptBar extends StatelessWidget {
  const SignInPromptBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: AppColors.mint,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.accountSignInPrompt,
                style: AppTypography.navigation.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: () => showAuthOptionsSheet(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkTeal,
                foregroundColor: AppColors.white,
                minimumSize: const Size(96, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: const StadiumBorder(),
                textStyle: AppTypography.button.copyWith(fontSize: 14),
              ),
              child: Text(l10n.accountSignIn),
            ),
          ],
        ),
      ),
    );
  }
}
