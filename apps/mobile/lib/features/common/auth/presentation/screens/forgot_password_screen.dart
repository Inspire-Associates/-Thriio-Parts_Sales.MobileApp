import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/utils/form_validators.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../../shared/widgets/feedback/app_toast.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_repository_provider.dart';
import '../widgets/auth_ui.dart';
import '../widgets/email_code_field.dart';
import '../widgets/password_widgets.dart';
import 'reset_password_screen.dart';

enum _ForgotStep { email, code }

/// "Forgot Password?": email -> 4-digit reset code -> new password on its
/// own screen ([ResetPasswordScreen]), opened only once the code is right.
///
/// The code proves the email, so this also works for accounts that never
/// had a password. On success the user is signed in (other devices are
/// logged out) and the screen closes.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.initialEmail,
    this.lockEmail = false,
  });

  final String? initialEmail;

  /// From Manage profile: the email is the account's and can't change.
  final bool lockEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _resendSeconds = 120;

  final _emailFormKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();

  _ForgotStep _step = _ForgotStep.email;
  bool _isLoading = false;
  String? _codeError;
  Timer? _resendTimer;
  int _resendRemaining = 0;

  /// The last code verified and the reset token it gave.
  ({String code, String token})? _verified;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _emailText => _email.text.trim();

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _goBack() {
    if (_step == _ForgotStep.code) {
      _resendTimer?.cancel();
      setState(() {
        _step = _ForgotStep.email;
        _codeError = null;
        _verified = null;
      });
      return;
    }
    _close();
  }

  Future<void> _sendCode({bool resend = false}) async {
    final l10n = AppLocalizations.of(context);
    if (!resend && !(_emailFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final sent = await _run(
      () => ref.read(authRepositoryProvider).requestPasswordReset(_emailText),
    );
    if (!sent || !mounted) return;

    setState(() {
      _step = _ForgotStep.code;
      _code.clear();
      _codeError = null;
      _verified = null;
    });
    _startResendTimer();
    if (resend) showAuthSnackBar(context, l10n.codeResent);
  }

  /// Checks the code, then opens the new-password screen.
  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    final code = _code.text;
    if (code.length != kEmailCodeLength) {
      setState(() => _codeError = l10n.codeRequired);
      return;
    }
    setState(() => _codeError = null);
    FocusScope.of(context).unfocus();

    // Back from the password screen with the same code: the code is
    // spent, but its token still works.
    var token = _verified?.code == code ? _verified!.token : null;
    if (token == null) {
      String? issued;
      final ok = await _run(
        () async => issued = await ref
            .read(authRepositoryProvider)
            .verifyResetCode(email: _emailText, code: code),
        onCodeFailure: (message) => setState(() => _codeError = message),
      );
      if (!ok || !mounted || issued == null) return;
      token = issued!;
      _verified = (code: code, token: token);
    }

    final messenger = ScaffoldMessenger.of(context);
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(resetToken: token!),
      ),
    );
    if (!mounted) return;

    if (done == false) {
      // The token expired or was used: a new code is needed.
      setState(() {
        _verified = null;
        _code.clear();
      });
    }
    if (done != true) return;

    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.buyerHome);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.passwordResetDone),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
  }

  Future<bool> _run(
    Future<void> Function() action, {
    void Function(String message)? onCodeFailure,
  }) async {
    if (_isLoading) return false;
    final l10n = AppLocalizations.of(context);
    setState(() => _isLoading = true);

    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      if (!mounted) return false;
      final message = authFailureMessage(l10n, failure);
      final codeProblem = {
        AuthFailureReason.invalidCode,
        AuthFailureReason.expiredCode,
        AuthFailureReason.tooManyAttempts,
      }.contains(failure.reason);

      if (failure.reason == AuthFailureReason.accountNotFound) {
        showAppToast(context, message);
      } else if (codeProblem && onCodeFailure != null) {
        onCodeFailure(message);
      } else {
        showAuthSnackBar(context, message);
      }
      return false;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendRemaining = _resendSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _resendRemaining--);
      if (_resendRemaining <= 0) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AuthPageScaffold(
      onBack: _goBack,
      canPop: _step == _ForgotStep.email,
      onPopBlocked: _goBack,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: AppLogo(width: 170)),
            const SizedBox(height: AppSpacing.md),
            AuthTitle(
              text: _step == _ForgotStep.email
                  ? l10n.forgotTitle
                  : l10n.resetVerifyTitle,
            ),
            const SizedBox(height: AppSpacing.xs),
            AuthSubtitle(
              text: _step == _ForgotStep.email
                  ? l10n.forgotSubtitle
                  : l10n.resetVerifySubtitle,
            ),
            const SizedBox(height: AppSpacing.md),
            const PasswordHero(sending: true),
            const SizedBox(height: AppSpacing.md),
            if (_step == _ForgotStep.email)
              _buildEmailStep(l10n)
            else
              _buildCodeStep(l10n),
            const SizedBox(height: AppSpacing.sm),
            // From Manage profile the top-left back arrow is enough.
            if (!widget.lockEmail) BackToLoginLink(onPressed: _close),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailStep(AppLocalizations l10n) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            icon: Icons.mail_outline_rounded,
            label: l10n.emailAddressLabel,
            hint: l10n.forgotEmailHint,
            controller: _email,
            enabled: !_isLoading,
            readOnly: widget.lockEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.go,
            autofillHints: const [AutofillHints.email],
            onFieldSubmitted: (_) => _sendCode(),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return l10n.emailRequired;
              if (!_emailPattern.hasMatch(text)) return l10n.emailInvalid;
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            text: l10n.forgotSend,
            icon: Icons.send_rounded,
            height: 52,
            width: double.infinity,
            isLoading: _isLoading,
            onPressed: _sendCode,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.darkPurple,
                  size: 28,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l10n.forgotInfo,
                    style: const TextStyle(
                      color: AppColors.textBody,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeStep(AppLocalizations l10n) {
    final minutes = (_resendRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_resendRemaining % 60).toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldLabel(icon: Icons.pin_outlined, text: l10n.resetCodeTitle),
        const SizedBox(height: 4),
        Text(
          '${l10n.codeSentTo} $_emailText',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.sm),
        EmailCodeField(
          controller: _code,
          semanticLabel: l10n.codeFieldLabel,
          enabled: !_isLoading,
          hasError: _codeError != null,
          onCompleted: (_) {
            setState(() => _codeError = null);
            _verify();
          },
        ),
        if (_codeError != null) ...[
          const SizedBox(height: 6),
          Text(
            _codeError!,
            style: const TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: _isLoading || _resendRemaining > 0
                ? null
                : () => _sendCode(resend: true),
            child: Text(
              _resendRemaining > 0
                  ? '${l10n.codeResend} $minutes:$seconds'
                  : l10n.codeResend,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPrimaryButton(
          text: l10n.resetVerifyButton,
          icon: Icons.verified_outlined,
          height: 52,
          width: double.infinity,
          isLoading: _isLoading,
          onPressed: _verify,
        ),
      ],
    );
  }
}

/// New password + strength + rules + confirmation, as in the
/// Create New Password design.
class NewPasswordFields extends StatefulWidget {
  const NewPasswordFields({
    super.key,
    required this.password,
    required this.confirm,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController password;
  final TextEditingController confirm;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  State<NewPasswordFields> createState() => _NewPasswordFieldsState();
}

class _NewPasswordFieldsState extends State<NewPasswordFields> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordField(
          label: l10n.newPasswordLabel,
          hint: l10n.newPasswordHint,
          controller: widget.password,
          enabled: widget.enabled,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: (_) => setState(() {}),
          validator: (value) =>
              PasswordRules(value ?? '').isValid ? null : l10n.passwordTooWeak,
        ),
        const SizedBox(height: 12),
        PasswordStrengthPanel(password: widget.password.text),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          label: l10n.confirmPasswordLabel,
          hint: l10n.confirmPasswordHint,
          controller: widget.confirm,
          enabled: widget.enabled,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => widget.onSubmitted?.call(),
          validator: (value) {
            if ((value ?? '').isEmpty) return l10n.passwordRequired;
            if (value != widget.password.text) return l10n.passwordsDontMatch;
            return null;
          },
        ),
      ],
    );
  }
}
