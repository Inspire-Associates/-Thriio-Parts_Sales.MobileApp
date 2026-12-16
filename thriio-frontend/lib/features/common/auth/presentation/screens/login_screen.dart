import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../../shared/widgets/feedback/app_toast.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_repository_provider.dart';
import '../widgets/auth_ui.dart';
import '../widgets/email_verification_step.dart';
import '../widgets/login_parts_hero.dart';

enum _LoginStep { email, code }

/// Passwordless login.
///
/// Step 1: email (or Google / Apple). Step 2: the 6-digit code sent by email.
/// There is no password and no "create an account" link; registration
/// starts from the profile popup on Home.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _resendSeconds = 120; // 2 minutes

  final _emailFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();

  _LoginStep _step = _LoginStep.email;
  bool _isLoading = false;
  String? _codeError;

  Timer? _resendTimer;
  int _resendRemaining = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String get _email => _emailController.text.trim();

  // =========================
  // Navigation
  // =========================

  void _goBack() {
    if (_step == _LoginStep.code) {
      _showEmailStep();
      return;
    }

    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.buyerHome);
    }
  }

  void _showEmailStep() {
    _resendTimer?.cancel();
    setState(() {
      _step = _LoginStep.email;
      _codeController.clear();
      _codeError = null;
    });
  }

  void _finishLogin() {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.buyerHome);
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.loginSuccess),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  // =========================
  // Actions
  // =========================

  Future<void> _sendCode() async {
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final sent = await _run(
      () => ref.read(authRepositoryProvider).requestEmailCode(_email),
    );

    if (!sent || !mounted) return;

    setState(() {
      _step = _LoginStep.code;
      _codeController.clear();
      _codeError = null;
    });

    _startResendTimer();
  }

  Future<void> _resendCode() async {
    final l10n = AppLocalizations.of(context);

    final sent = await _run(
      () => ref.read(authRepositoryProvider).requestEmailCode(_email),
    );

    if (!sent || !mounted) return;

    setState(() {
      _codeController.clear();
      _codeError = null;
    });

    _startResendTimer();

    showAuthSnackBar(context, l10n.codeResent);
  }

  Future<void> _verifyCode() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text;

    if (code.length != 6) {
      setState(() => _codeError = l10n.codeRequired);
      return;
    }

    final ok = await _run(
      () => ref
          .read(authRepositoryProvider)
          .verifyEmailCode(email: _email, code: code),
      onFailure: (message) => setState(() => _codeError = message),
    );

    if (ok && mounted) _finishLogin();
  }

  Future<void> _signInWith(
    String provider,
    Future<void> Function(AuthRepository repository) signIn,
  ) async {
    final l10n = AppLocalizations.of(context);

    final ok = await _run(
      () => signIn(ref.read(authRepositoryProvider)),
      notAvailableMessage: l10n.socialComingSoon(provider),
    );

    if (ok && mounted) _finishLogin();
  }

  /// Runs [action] with the loading state on. Returns true on success.
  /// Errors are shown via [onFailure], or as a snack bar.
  Future<bool> _run(
    Future<void> Function() action, {
    void Function(String message)? onFailure,
    String? notAvailableMessage,
  }) async {
    if (_isLoading) return false;

    final l10n = AppLocalizations.of(context);

    setState(() {
      _isLoading = true;
      _codeError = null;
    });

    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      // Closing the Google / Apple sheet is not an error.
      if (!mounted || failure.reason == AuthFailureReason.cancelled) {
        return false;
      }

      final message = authFailureMessage(
        l10n,
        failure,
        notAvailableMessage: notAvailableMessage,
      );

      if (failure.reason == AuthFailureReason.accountNotFound) {
        showAppToast(context, message);
      } else if (onFailure != null) {
        onFailure(message);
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

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Android back on the code step returns to the email step.
    return AuthPageScaffold(
      onBack: _goBack,
      canPop: _step == _LoginStep.email,
      onPopBlocked: _showEmailStep,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: _step == _LoginStep.email
            ? _buildEmailStep(l10n)
            : Padding(
                key: const ValueKey(_LoginStep.code),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: EmailVerificationStep(
                  email: _email,
                  codeController: _codeController,
                  isLoading: _isLoading,
                  errorText: _codeError,
                  resendRemaining: _resendRemaining,
                  onVerify: _verifyCode,
                  onResend: _resendCode,
                  onChangeEmail: _showEmailStep,
                ),
              ),
      ),
    );
  }

  Widget _buildEmailStep(AppLocalizations l10n) {
    return Column(
      key: const ValueKey(_LoginStep.email),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AppLogo(width: 190)),

        const SizedBox(height: AppSpacing.md),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AuthTitle(text: l10n.loginWelcomeBack),
        ),

        const SizedBox(height: AppSpacing.xs),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AuthSubtitle(text: l10n.loginSubtitle),
        ),

        const SizedBox(height: AppSpacing.md),

        const LoginPartsHero(),

        const SizedBox(height: AppSpacing.md),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _emailFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthFieldLabel(
                      icon: Icons.mail_outline_rounded,
                      text: l10n.emailLabel,
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    TextFormField(
                      controller: _emailController,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.go,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: authInputDecoration(l10n.emailHint),
                      onFieldSubmitted: (_) => _sendCode(),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return l10n.emailRequired;
                        if (!_emailPattern.hasMatch(text)) {
                          return l10n.emailInvalid;
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    Text(
                      l10n.loginEmailHelp,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              AppPrimaryButton(
                text: l10n.loginContinue,
                icon: Icons.login_rounded,
                height: 50,
                width: double.infinity,
                isLoading: _isLoading,
                onPressed: _sendCode,
              ),

              const SizedBox(height: 20),

              AuthOrDivider(text: l10n.orContinueWith),

              const SizedBox(height: 12),

              AuthSocialButtons(
                onGoogle: _isLoading
                    ? null
                    : () => _signInWith('Google', (r) => r.signInWithGoogle()),
                onApple: _isLoading
                    ? null
                    : () => _signInWith('Apple', (r) => r.signInWithApple()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
