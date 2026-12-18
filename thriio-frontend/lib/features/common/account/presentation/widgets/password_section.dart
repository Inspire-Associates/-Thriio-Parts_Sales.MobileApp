import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../../auth/presentation/screens/forgot_password_screen.dart';
import '../../../auth/presentation/screens/set_password_screen.dart';
import '../../application/account_controller.dart';
import 'account_section.dart';

/// True once the signed-in account is loaded and has no password yet: it
/// can only log in with an email code. False while loading, so no reminder
/// flashes for accounts that do have one.
final needsPasswordProvider = Provider.autoDispose<bool>((ref) {
  if (ref.watch(currentUserProvider) == null) return false;
  return ref.watch(accountDetailsProvider).value?.hasPassword == false;
});

/// Opens "Create password" for the signed-in account, then reloads it so
/// the reminders go away.
Future<void> openCreatePassword(NavigatorState navigator, WidgetRef ref) async {
  final email = ref.read(currentUserProvider)?.email;
  if (email == null) return;

  await navigator.push(
    MaterialPageRoute<bool>(
      builder: (_) => SetPasswordScreen(hasPassword: false, email: email),
    ),
  );
  ref.invalidate(accountDetailsProvider);
}

/// Small amber "Add your password" tag. Tapping it opens Create password.
class AddPasswordTag extends ConsumerWidget {
  const AddPasswordTag({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(needsPasswordProvider)) return const SizedBox.shrink();

    return Semantics(
      button: true,
      child: Material(
        color: const Color(0xFFFFF4E0),
        shape: const StadiumBorder(side: BorderSide(color: AppColors.warning)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openCreatePassword(Navigator.of(context), ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.key_rounded,
                  size: 15,
                  color: Color(0xFF92400E),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context).passwordMissingTag,
                    style: AppTypography.navigation.copyWith(
                      fontSize: 12,
                      color: const Color(0xFF92400E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Password & login": Create password (or Change password once there is
/// one) and Forgot password.
class PasswordSection extends ConsumerWidget {
  const PasswordSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final email = ref.watch(currentUserProvider.select((user) => user?.email));
    if (email == null) return const SizedBox.shrink();

    // Until the account is loaded, offer "Create": the server asks for the
    // current password anyway if there is one.
    final hasPassword =
        ref.watch(accountDetailsProvider).value?.hasPassword ?? false;
    final needsPassword = ref.watch(needsPasswordProvider);

    Future<void> open(Widget page) async {
      await Navigator.of(context)
          .push(MaterialPageRoute<bool>(builder: (_) => page));
      // A password was created, changed or reset.
      ref.invalidate(accountDetailsProvider);
    }

    return AccountSection.menu(
      title: l10n.accountPasswordSection,
      items: [
        AccountItem(
          hasPassword ? Icons.password_rounded : Icons.lock_outline_rounded,
          hasPassword ? l10n.manageChangePassword : l10n.manageCreatePassword,
          () => open(SetPasswordScreen(hasPassword: hasPassword, email: email)),
          subtitle: hasPassword
              ? l10n.manageChangePasswordSubtitle
              : l10n.manageCreatePasswordSubtitle,
          tag: needsPassword ? l10n.passwordRecommendedTag : null,
        ),
        AccountItem(
          Icons.lock_reset_rounded,
          l10n.manageForgotPassword,
          () =>
              open(ForgotPasswordScreen(initialEmail: email, lockEmail: true)),
          subtitle: l10n.manageForgotPasswordSubtitle,
        ),
      ],
    );
  }
}
