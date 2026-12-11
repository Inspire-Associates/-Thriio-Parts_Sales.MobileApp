import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/backgrounds/light_brand_wave.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_repository_provider.dart';
import '../widgets/email_code_field.dart';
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
  static const int _resendSeconds = 30;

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

    messenger.showSnackBar(_snackBar(l10n.loginSuccess));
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

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(_snackBar(l10n.codeResent));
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
      if (!mounted) return false;

      final message = switch (failure.reason) {
        AuthFailureReason.invalidCode => l10n.codeInvalid,
        AuthFailureReason.expiredCode => l10n.codeExpired,
        AuthFailureReason.tooManyAttempts => l10n.codeTooManyAttempts,
        AuthFailureReason.network => l10n.authNetworkError,
        AuthFailureReason.notAvailable =>
          notAvailableMessage ?? l10n.authNetworkError,
      };

      if (onFailure != null) {
        onFailure(message);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(_snackBar(message));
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

  SnackBar _snackBar(String message) {
    return SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primary,
    );
  }

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Android back on the code step returns to the email step.
    return PopScope(
      canPop: _step == _LoginStep.email,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _showEmailStep();
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            Positioned(
              top: -170,
              left: -150,
              child: IgnorePointer(
                child: Container(
                  width: 340,
                  height: 290,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.lavender,
                        AppColors.secondary.withValues(alpha: 0.24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(child: LightBrandWave(height: 58)),
            ),

            SafeArea(
              child: Column(
                children: [
                  // Top bar: back + language (same style as Home)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      0,
                    ),
                    child: Row(
                      children: [
                        _TopBarButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: l10n.back,
                          onPressed: _goBack,
                        ),
                        const Spacer(),
                        const LanguageSelector(),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(0, 4, 0, 70),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: AnimatedSwitcher(
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            child: _step == _LoginStep.email
                                ? _buildEmailStep(l10n)
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                    ),
                                    child: _buildCodeStep(l10n),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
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
          child: _Title(text: l10n.loginWelcomeBack),
        ),

        const SizedBox(height: AppSpacing.xs),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _Subtitle(text: l10n.loginSubtitle),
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
                    _FieldLabel(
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
                      decoration: _inputDecoration(l10n.emailHint),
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

              _OrDivider(text: l10n.orContinueWith),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _SocialButton(
                      label: 'Google',
                      leading: const Text(
                        'G',
                        style: TextStyle(
                          color: Color(0xFF4285F4),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () => _signInWith(
                              'Google',
                              (r) => r.signInWithGoogle(),
                            ),
                    ),
                  ),

                  const SizedBox(width: AppSpacing.sm + 4),

                  Expanded(
                    child: _SocialButton(
                      label: 'Apple',
                      leading: const Icon(
                        Icons.apple,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      onPressed: _isLoading
                          ? null
                          : () => _signInWith(
                              'Apple',
                              (r) => r.signInWithApple(),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCodeStep(AppLocalizations l10n) {
    return Column(
      key: const ValueKey(_LoginStep.code),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AppLogo(width: 180)),
        const SizedBox(height: AppSpacing.lg),

        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.lavender,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_unread_outlined,
              color: AppColors.darkPurple,
              size: 36,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        _Title(text: l10n.codeTitle),

        const SizedBox(height: AppSpacing.sm),

        _Subtitle(text: l10n.codeSubtitle(_email)),

        const SizedBox(height: AppSpacing.lg),

        EmailCodeField(
          controller: _codeController,
          semanticLabel: l10n.codeFieldLabel,
          enabled: !_isLoading,
          hasError: _codeError != null,
          onCompleted: (_) => _verifyCode(),
        ),

        if (_codeError != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              _codeError!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.lg),

        AppPrimaryButton(
          text: l10n.codeVerify,
          icon: Icons.login_rounded,
          width: double.infinity,
          isLoading: _isLoading,
          onPressed: _verifyCode,
        ),

        const SizedBox(height: AppSpacing.sm),

        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _LinkButton(
              text: l10n.codeChangeEmail,
              onPressed: _isLoading ? null : _showEmailStep,
            ),
            _LinkButton(
              text: _resendRemaining > 0
                  ? l10n.codeResendIn(_resendRemaining)
                  : l10n.codeResend,
              onPressed: _isLoading || _resendRemaining > 0
                  ? null
                  : _resendCode,
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    OutlineInputBorder border(Color color, [double width = 1.3]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      disabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.secondary, 1.8),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 1.8),
    );
  }
}

// =========================
// Small building blocks
// =========================

class _Title extends StatelessWidget {
  const _Title({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 32,
          height: 1.15,
          letterSpacing: -0.7,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 16,
        height: 1.4,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Flexible(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}

class _TopBarButton extends StatelessWidget {
  const _TopBarButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Ink(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
        ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.darkPurple,
        disabledForegroundColor: AppColors.textSecondary,
        minimumSize: const Size(48, 44),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      child: Text(text),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onPressed,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ExcludeSemantics(child: leading),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
