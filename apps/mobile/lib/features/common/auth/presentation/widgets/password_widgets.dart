import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/utils/form_validators.dart';
import '../../../../../l10n/app_localizations.dart';
import 'auth_ui.dart';

/// Label + password input with a show / hide eye.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
    this.enabled = true,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.onChanged,
    this.autofillHints = const [AutofillHints.password],
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final Iterable<String> autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldLabel(icon: Icons.lock_outline_rounded, text: widget.label),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          obscureText: !_visible,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          decoration: authInputDecoration(
            widget.hint,
            suffixIcon: IconButton(
              tooltip: _visible ? l10n.passwordHide : l10n.passwordShow,
              icon: Icon(
                _visible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
              ),
              onPressed: () => setState(() => _visible = !_visible),
            ),
          ).copyWith(errorMaxLines: 3),
        ),
      ],
    );
  }
}

/// "Password Strength: Strong" with 4 bars, and the 5 rules ticked off.
class PasswordStrengthPanel extends StatelessWidget {
  const PasswordStrengthPanel({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rules = PasswordRules(password);
    final score = rules.score;

    // 0-1 rules: weak, 2-3: fair, 4: good, 5: strong.
    final (String label, Color color, int bars) = switch (score) {
      5 => (l10n.passwordStrengthStrong, AppColors.accent, 4),
      4 => (l10n.passwordStrengthGood, AppColors.darkTeal, 3),
      2 || 3 => (l10n.passwordStrengthFair, AppColors.warning, 2),
      _ => (
        l10n.passwordStrengthWeak,
        AppColors.error,
        password.isEmpty ? 0 : 1,
      ),
    };

    final checks = [
      (rules.hasLength, l10n.passwordRuleLength),
      (rules.hasUpper, l10n.passwordRuleUpper),
      (rules.hasLower, l10n.passwordRuleLower),
      (rules.hasNumber, l10n.passwordRuleNumber),
      (rules.hasSpecial, l10n.passwordRuleSpecial),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 6,
            spacing: 12,
            children: [
              Text.rich(
                TextSpan(
                  text: '${l10n.passwordStrength} ',
                  children: [
                    if (password.isNotEmpty)
                      TextSpan(
                        text: label,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              Semantics(
                label: password.isEmpty ? null : label,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Container(
                        width: 34,
                        height: 7,
                        margin: const EdgeInsetsDirectional.only(start: 5),
                        decoration: BoxDecoration(
                          color: i < bars ? color : AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns =
                  constraints.maxWidth >= 330 &&
                  MediaQuery.textScalerOf(context).scale(1) <= 1.2;
              final width = twoColumns
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (final (met, text) in checks)
                    SizedBox(
                      width: width,
                      child: _RuleRow(met: met, text: text),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.met, required this.text});

  final bool met;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 20,
          color: met ? AppColors.accent : AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: AppColors.textBody),
          ),
        ),
      ],
    );
  }
}

/// Shield with a lock, a password strip and a check badge (or a paper
/// plane for "send code"). Drawn with shapes: no product photos.
class PasswordHero extends StatelessWidget {
  const PasswordHero({super.key, this.sending = false});

  /// True on "Forgot password?": an envelope with a paper plane badge.
  final bool sending;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 200,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                  color: AppColors.lavender,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 112,
                height: 124,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.secondary, AppColors.darkPurple],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(22),
                    topRight: const Radius.circular(22),
                    bottomLeft: Radius.circular(sending ? 22 : 60),
                    bottomRight: Radius.circular(sending ? 22 : 60),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      sending ? Icons.mail_lock_outlined : Icons.lock_rounded,
                      size: 46,
                      color: AppColors.white,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '* * * *',
                        style: TextStyle(
                          color: AppColors.darkPurple,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 6,
                right: 16,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 3),
                  ),
                  child: Icon(
                    sending ? Icons.send_rounded : Icons.check_rounded,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "← Back to Log In" link.
class BackToLoginLink extends StatelessWidget {
  const BackToLoginLink({super.key, required this.onPressed, this.text});

  final VoidCallback onPressed;

  /// Defaults to "Back to Log In".
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.secondary),
        label: Text(
          text ?? AppLocalizations.of(context).backToLogin,
          style: const TextStyle(
            color: AppColors.darkPurple,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
