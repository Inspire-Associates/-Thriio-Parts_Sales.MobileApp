import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_repository_provider.dart';
import '../widgets/auth_ui.dart';
import '../widgets/password_widgets.dart';
import 'forgot_password_screen.dart';

/// "Forgot Password?" last step, opened once the reset code is verified:
/// the new password and its confirmation.
///
/// Pops `true` once the password is set (the user is then signed in), and
/// `false` with a message when [resetToken] expired or was used, so the
/// user asks for a new code. The back arrow pops `null`.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.resetToken});

  final String resetToken;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);

    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(
            resetToken: widget.resetToken,
            newPassword: _password.text,
          );
      if (mounted) navigator.pop(true);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      showAuthSnackBar(context, authFailureMessage(l10n, failure));
      // The token is spent or too old: back to ask for a new code.
      if (failure.reason == AuthFailureReason.expiredCode) {
        navigator.pop(false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AuthPageScaffold(
      onBack: () => Navigator.of(context).pop(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AppLogo(width: 170)),
              const SizedBox(height: AppSpacing.md),
              AuthTitle(text: l10n.createPasswordTitle),
              const SizedBox(height: AppSpacing.xs),
              AuthSubtitle(text: l10n.createPasswordSubtitle),
              const SizedBox(height: AppSpacing.md),
              const PasswordHero(sending: false),
              const SizedBox(height: AppSpacing.md),
              NewPasswordFields(
                password: _password,
                confirm: _confirm,
                enabled: !_isLoading,
                onSubmitted: _submit,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                text: l10n.updatePassword,
                icon: Icons.verified_user_outlined,
                height: 52,
                width: double.infinity,
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
