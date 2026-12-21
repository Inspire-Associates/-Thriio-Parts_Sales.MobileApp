import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import 'auth_options_sheet.dart';
import 'password_section.dart';

/// Slim mint strip: a short message and a teal pill button.
class PromptStrip extends StatelessWidget {
  const PromptStrip({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 12, 8),
  });

  final String message;
  final String actionLabel;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mint,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: AppTypography.navigation.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkTeal,
                foregroundColor: AppColors.white,
                minimumSize: const Size(96, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: const StadiumBorder(),
                textStyle: AppTypography.button.copyWith(fontSize: 14),
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Strip above the bottom navigation that invites a guest to sign in.
class SignInPromptBar extends StatelessWidget {
  const SignInPromptBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PromptStrip(
      message: l10n.accountSignInPrompt,
      actionLabel: l10n.accountSignIn,
      onPressed: () => showAuthOptionsSheet(context),
    );
  }
}

/// The same strip for an account without a password: "Add password".
/// Nothing once it has one.
class AddPasswordPromptBar extends ConsumerWidget {
  const AddPasswordPromptBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(needsPasswordProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);

    return PromptStrip(
      message: l10n.passwordPromptShort,
      actionLabel: l10n.passwordAddAction,
      onPressed: () =>
          openCreatePassword(Navigator.of(context, rootNavigator: true), ref),
    );
  }
}
