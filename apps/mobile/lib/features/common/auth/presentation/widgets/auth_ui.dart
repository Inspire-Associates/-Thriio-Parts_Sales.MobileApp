import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/constants/auth_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/backgrounds/light_brand_wave.dart';
import '../../../../../shared/widgets/forms/field_pair.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';
import '../../domain/repositories/auth_repository.dart';

/// Shared building blocks for the login and registration screens.

// =========================
// Page frame
// =========================

/// White page with the lavender corner, bottom wave, and the top bar
/// (back button + language selector). [child] scrolls.
class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    super.key,
    required this.onBack,
    required this.child,
    this.canPop = true,
    this.onPopBlocked,
    this.scrollController,
  });

  final VoidCallback onBack;
  final Widget child;

  /// Lets multi-step screens jump back to the top between steps.
  final ScrollController? scrollController;

  /// When false, Android back calls [onPopBlocked] instead of leaving.
  final bool canPop;
  final VoidCallback? onPopBlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) onPopBlocked?.call();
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
                          onPressed: onBack,
                        ),
                        const Spacer(),
                        const LanguageSelector(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(0, 4, 0, 70),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: child,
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

// =========================
// Text
// =========================

class AuthTitle extends StatelessWidget {
  const AuthTitle({super.key, required this.text, this.fontSize = 32});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.primary,
          fontSize: fontSize,
          height: 1.15,
          letterSpacing: -0.7,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class AuthSubtitle extends StatelessWidget {
  const AuthSubtitle({super.key, required this.text});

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

/// Section heading inside a long form, e.g. "Billing address".
class AuthSectionHeader extends StatelessWidget {
  const AuthSectionHeader({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: AppColors.darkPurple, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel({super.key, required this.icon, required this.text});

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
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key, required this.text});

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

// =========================
// Inputs
// =========================

InputDecoration authInputDecoration(String hint, {Widget? suffixIcon}) {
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
    suffixIcon: suffixIcon,
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    disabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.secondary, 1.8),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error, 1.8),
  );
}

/// Label (icon + text) above a text field. In a [FieldPair] the pair
/// draws the label.
class AuthTextField extends StatelessWidget implements PairableField {
  const AuthTextField({
    super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
    this.readOnly = false,
    this.onFieldSubmitted,
    this.helperText,
    this.focusNode,
    this.onChanged,
    this.prefix,
  });

  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  /// Shown inside the field before the text, e.g. a phone calling code.
  final Widget? prefix;
  final IconData icon;
  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool enabled;
  final bool readOnly;
  final ValueChanged<String>? onFieldSubmitted;
  final String? helperText;

  @override
  Widget pairLabel(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: AuthFieldLabel(icon: icon, text: label),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!FieldLabelScope.labelHidden(context)) pairLabel(context),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          enabled: enabled,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          textCapitalization: textCapitalization,
          autocorrect: false,
          decoration: authInputDecoration(hint).copyWith(
            prefixIcon: prefix,
            helperText: helperText,
            helperMaxLines: 3,
            suffixIcon: readOnly
                ? const Icon(Icons.verified_rounded, color: AppColors.accent)
                : null,
          ),
          validator: validator,
          onFieldSubmitted: onFieldSubmitted,
        ),
      ],
    );
  }
}

// =========================
// Google / Apple
// =========================

class AuthSocialButtons extends StatelessWidget {
  const AuthSocialButtons({
    super.key,
    required this.onGoogle,
    required this.onApple,
  });

  final VoidCallback? onGoogle;
  final VoidCallback? onApple;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SocialButton(
            label: 'Google',
            // Decorative: the "Google" label already names the button.
            leading: SvgPicture.asset(
              AuthAssets.googleIcon,
              width: 22,
              height: 22,
              excludeFromSemantics: true,
            ),
            onPressed: onGoogle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 4),
        Expanded(
          child: _SocialButton(
            label: 'Apple',
            // Decorative: the "Apple" label already names the button.
            leading: SvgPicture.asset(
              AuthAssets.appleIcon,
              width: 22,
              height: 22,
              excludeFromSemantics: true,
            ),
            onPressed: onApple,
          ),
        ),
      ],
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

// =========================
// Messages
// =========================

String authFailureMessage(
  AppLocalizations l10n,
  AuthFailure failure, {
  String? notAvailableMessage,
}) {
  return switch (failure.reason) {
    AuthFailureReason.invalidCode => l10n.codeInvalid,
    AuthFailureReason.expiredCode => l10n.codeExpired,
    AuthFailureReason.tooManyAttempts => l10n.codeTooManyAttempts,
    AuthFailureReason.emailAlreadyUsed => l10n.emailAlreadyUsed,
    AuthFailureReason.companyNumberAlreadyUsed => l10n.companyNumberAlreadyUsed,
    AuthFailureReason.registrationNumberAlreadyUsed =>
      l10n.registrationNumberAlreadyUsed,
    AuthFailureReason.accountNotFound => l10n.authAccountNotFound,
    AuthFailureReason.invalidCredentials => l10n.invalidCredentials,
    AuthFailureReason.wrongPassword => l10n.wrongCurrentPassword,
    AuthFailureReason.network => l10n.authNetworkError,
    AuthFailureReason.invalidImage => l10n.photoInvalid,
    AuthFailureReason.invalidFile => l10n.sellerFileInvalid,
    AuthFailureReason.documentsMissing => l10n.sellerDocumentsMissing,
    AuthFailureReason.documentsRejected => l10n.sellerDocumentsRejected,
    AuthFailureReason.authorizedIdRequired => l10n.authorizedIdRequired,
    AuthFailureReason.applicationLocked => l10n.sellerApplicationLocked,
    AuthFailureReason.partUnavailable => l10n.checkoutPartUnavailable,
    AuthFailureReason.addressRequired => l10n.checkoutAddressRequired,
    AuthFailureReason.notAllowed => l10n.cartSellerNotAllowed,
    AuthFailureReason.sessionExpired => l10n.authSessionExpired,
    AuthFailureReason.notAvailable =>
      notAvailableMessage ?? l10n.authNetworkError,
    // Screens skip the message for a closed sheet.
    AuthFailureReason.cancelled => '',
  };
}

/// [above] is the height of buttons at the bottom of the page that must stay
/// free.
void showAuthSnackBar(
  BuildContext context,
  String message, {
  double above = 0,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: above == 0 ? null : EdgeInsets.fromLTRB(15, 5, 15, above + 6),
        backgroundColor: AppColors.primary,
      ),
    );
}
