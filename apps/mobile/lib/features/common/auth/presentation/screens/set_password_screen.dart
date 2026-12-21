import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../account/application/account_controller.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_repository_provider.dart';
import '../widgets/auth_ui.dart';
import '../widgets/password_widgets.dart';
import 'forgot_password_screen.dart';

/// Manage profile: "Create password" (first one) or "Change password"
/// (needs the current one; a forgotten one is reset by email code).
class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({
    super.key,
    required this.hasPassword,
    required this.email,
  });

  final bool hasPassword;

  /// The account's email, for "Forgot password?".
  final String email;

  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    try {
      await ref
          .read(authRepositoryProvider)
          .setPassword(
            newPassword: _password.text,
            currentPassword: widget.hasPassword ? _current.text : null,
          );
      if (!mounted) return;
      // "Add your password" reminders go away wherever they are shown.
      ref.invalidate(accountDetailsProvider);
      navigator.pop(true);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.hasPassword ? l10n.passwordUpdated : l10n.passwordCreated,
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.primary,
          ),
        );
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      showAuthSnackBar(
        context,
        failure.reason == AuthFailureReason.tooManyAttempts
            ? l10n.passwordTooManyAttempts
            : authFailureMessage(l10n, failure),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _forgot() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) =>
            ForgotPasswordScreen(initialEmail: widget.email, lockEmail: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AuthPageScaffold(
      onBack: () => Navigator.of(context).maybePop(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AppLogo(width: 170)),
              const SizedBox(height: AppSpacing.md),
              AuthTitle(
                text: widget.hasPassword
                    ? l10n.changePasswordTitle
                    : l10n.createPasswordTitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              AuthSubtitle(text: l10n.createPasswordSubtitle),
              const SizedBox(height: AppSpacing.md),
              const PasswordHero(),
              const SizedBox(height: AppSpacing.md),
              if (widget.hasPassword) ...[
                PasswordField(
                  label: l10n.currentPasswordLabel,
                  hint: l10n.currentPasswordHint,
                  controller: _current,
                  enabled: !_saving,
                  validator: (value) =>
                      (value ?? '').isEmpty ? l10n.passwordRequired : null,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _saving ? null : _forgot,
                    child: Text(l10n.forgotPasswordLink),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              NewPasswordFields(
                password: _password,
                confirm: _confirm,
                enabled: !_saving,
                onSubmitted: _save,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                text: l10n.updatePassword,
                icon: Icons.verified_user_outlined,
                height: 52,
                width: double.infinity,
                isLoading: _saving,
                onPressed: _save,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
