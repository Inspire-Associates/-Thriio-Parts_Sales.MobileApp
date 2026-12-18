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
import '../widgets/password_widgets.dart';
import '../../../account/presentation/widgets/sign_in_prompt_bar.dart';
import 'set_password_screen.dart';

enum _LoginStep { email, password, code }

/// Login.
///
/// Step 1: email (or Google / Apple), then "Continue". An account with a
/// password asks for it (with "Forgot password?" and "Email me a code
/// instead"); one without gets the 4-digit code by email straight away.
/// Passwords are created in Manage profile, not at registration. There is
/// no "create an account" link; registration starts from the Account tab.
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
  final _passwordFormKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  _LoginStep _step = _LoginStep.email;
  bool _isLoading = false;
  String? _codeError;
  String? _passwordError;

  /// The email has no password, so Continue went straight to the code.
  bool _codeOnlyAccount = false;

  Timer? _resendTimer;
  int _resendRemaining = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String get _email => _emailController.text.trim();

  // =========================
  // Navigation
  // =========================

  void _goBack() {
    if (_step != _LoginStep.email) {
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
      _passwordController.clear();
      _codeError = null;
      _passwordError = null;
    });
  }

  /// [remindPassword]: the account has no password yet, so the message
  /// offers to add one.
  void _finishLogin({bool remindPassword = false}) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // The login screen closes now; the message's button outlives it.
    final navigator = Navigator.of(context, rootNavigator: true);
    final email = _email;

    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.buyerHome);
    }

    messenger.hideCurrentSnackBar();

    if (!remindPassword) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.loginSuccess),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    // A slim strip like "Sign in to unlock your experience".
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.mint,
        elevation: 2,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        clipBehavior: Clip.antiAlias,
        duration: const Duration(seconds: 6),
        persist: false,
        content: PromptStrip(
          message: l10n.passwordPromptShort,
          actionLabel: l10n.passwordAddAction,
          padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
          onPressed: () {
            messenger.hideCurrentSnackBar();
            navigator.push(
              MaterialPageRoute<bool>(
                builder: (_) =>
                    SetPasswordScreen(hasPassword: false, email: email),
              ),
            );
          },
        ),
      ),
    );
  }

  // =========================
  // Actions
  // =========================

  /// "Continue": the password step, or the code step with a code sent.
  Future<void> _continue() async {
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    var method = LoginMethod.code;
    final ok = await _run(() async {
      method = await ref.read(authRepositoryProvider).startLogin(_email);
    });

    if (!ok || !mounted) return;

    // Straight to the code: this account has no password yet.
    _codeOnlyAccount = method != LoginMethod.password;

    if (method == LoginMethod.password) {
      setState(() {
        _step = _LoginStep.password;
        _passwordController.clear();
        _passwordError = null;
      });
      return;
    }
    _showCodeStep();
  }

  /// "Email me a code instead" on the password step.
  Future<void> _sendCode() async {
    final sent = await _run(
      () => ref.read(authRepositoryProvider).requestEmailCode(_email),
    );
    if (sent && mounted) _showCodeStep();
  }

  void _showCodeStep() {
    setState(() {
      _step = _LoginStep.code;
      _codeController.clear();
      _codeError = null;
    });
    _startResendTimer();
  }

  Future<void> _loginWithPassword() async {
    final l10n = AppLocalizations.of(context);
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final ok = await _run(
      () => ref
          .read(authRepositoryProvider)
          .loginWithPassword(email: _email, password: _passwordController.text),
      onFailure: (message) => setState(() => _passwordError = message),
      tooManyAttemptsMessage: l10n.passwordTooManyAttempts,
    );

    if (ok && mounted) _finishLogin();
  }

  Future<void> _forgotPassword() async {
    final signedIn = await context.push<bool>(
      AppRoutes.forgotPassword,
      extra: _email,
    );
    // The reset signed the user in: leave the login screen too.
    if (signedIn == true && mounted) {
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(AppRoutes.buyerHome);
      }
    }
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

    if (code.length != kEmailCodeLength) {
      setState(() => _codeError = l10n.codeRequired);
      return;
    }

    final ok = await _run(
      () => ref
          .read(authRepositoryProvider)
          .verifyEmailCode(email: _email, code: code),
      onFailure: (message) => setState(() => _codeError = message),
    );

    if (ok && mounted) _finishLogin(remindPassword: _codeOnlyAccount);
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
    String? tooManyAttemptsMessage,
  }) async {
    if (_isLoading) return false;

    final l10n = AppLocalizations.of(context);

    setState(() {
      _isLoading = true;
      _codeError = null;
      _passwordError = null;
    });

    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      // Closing the Google / Apple sheet is not an error.
      if (!mounted || failure.reason == AuthFailureReason.cancelled) {
        return false;
      }

      final message =
          failure.reason == AuthFailureReason.tooManyAttempts &&
              tooManyAttemptsMessage != null
          ? tooManyAttemptsMessage
          : authFailureMessage(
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
        child: switch (_step) {
          _LoginStep.email => _buildEmailStep(l10n),
          _LoginStep.password => _buildPasswordStep(l10n),
          _LoginStep.code => Padding(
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
        },
      ),
    );
  }

  Widget _buildPasswordStep(AppLocalizations l10n) {
    return Padding(
      key: const ValueKey(_LoginStep.password),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Form(
        key: _passwordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: AppLogo(width: 170)),
            const SizedBox(height: AppSpacing.md),
            AuthTitle(text: l10n.loginPasswordTitle),
            const SizedBox(height: AppSpacing.xs),
            // The email, with a way to change it.
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _email,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _showEmailStep,
                  child: Text(l10n.codeChangeEmail),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const PasswordHero(),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              label: l10n.passwordLabel,
              hint: l10n.passwordHint,
              controller: _passwordController,
              enabled: !_isLoading,
              textInputAction: TextInputAction.go,
              onFieldSubmitted: (_) => _loginWithPassword(),
              validator: (value) =>
                  (value ?? '').isEmpty ? l10n.passwordRequired : null,
            ),
            if (_passwordError != null) ...[
              const SizedBox(height: 6),
              Text(
                _passwordError!,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _isLoading ? null : _forgotPassword,
                child: Text(l10n.forgotPasswordLink),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppPrimaryButton(
              text: l10n.loginWithPassword,
              icon: Icons.login_rounded,
              height: 50,
              width: double.infinity,
              isLoading: _isLoading,
              onPressed: _loginWithPassword,
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: TextButton.icon(
                onPressed: _isLoading ? null : _sendCode,
                icon: const Icon(Icons.mark_email_read_outlined),
                label: Text(l10n.loginUseCodeInstead),
              ),
            ),
          ],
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
                      onFieldSubmitted: (_) => _continue(),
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
                onPressed: _continue,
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
