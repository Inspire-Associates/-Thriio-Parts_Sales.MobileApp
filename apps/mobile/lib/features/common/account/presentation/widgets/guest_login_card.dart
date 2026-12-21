import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import 'auth_options_sheet.dart';

/// Welcome text and the "Sign in / Register" pill, shown to guests.
class GuestLoginCard extends StatelessWidget {
  const GuestLoginCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.accountWelcomeTitle,
            style: AppTypography.hero.copyWith(
              fontSize: 28,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 270),
          child: Text(
            l10n.accountWelcomeSubtitle,
            style: AppTypography.body.copyWith(
              fontSize: 14,
              height: 1.4,
              color: AppColors.white.withValues(alpha: 0.88),
            ),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => showAuthOptionsSheet(context),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.darkTeal,
            foregroundColor: AppColors.white,
            minimumSize: const Size(190, 50),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            shape: const StadiumBorder(),
            textStyle: AppTypography.button,
          ),
          child: Text(l10n.accountSignInRegister),
        ),
      ],
    );
  }
}
