import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import 'email_code_field.dart';
import 'email_verification_hero.dart';

export 'email_code_field.dart' show kEmailCodeLength;

/// "Verify Your Email" step shared by login and registration.
class EmailVerificationStep extends StatelessWidget {
  const EmailVerificationStep({
    super.key,
    required this.email,
    required this.codeController,
    required this.isLoading,
    required this.errorText,
    required this.resendRemaining,
    required this.onVerify,
    required this.onResend,
    required this.onChangeEmail,
  });

  final String email;
  final TextEditingController codeController;
  final bool isLoading;
  final String? errorText;

  /// Seconds left before "Resend Code" unlocks.
  final int resendRemaining;

  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onChangeEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final String minutes = (resendRemaining ~/ 60).toString().padLeft(2, '0');
    final String seconds = (resendRemaining % 60).toString().padLeft(2, '0');
    final String countdown = '$minutes:$seconds';
    final bool canResend = !isLoading && resendRemaining <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // =========================
        // Brand Logo
        // =========================
        const Center(child: AppLogo(width: 180)),

        const SizedBox(height: 24),

        // =========================
        // Verification Heading
        // =========================
        Semantics(
          header: true,
          child: Text(
            l10n.codeTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Manrope',
              color: AppColors.primary,
              fontSize: 29,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              height: 1.15,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // =========================
        // Verification Description
        // =========================
        Text(
          l10n.codeSentTo,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 5),

        // =========================
        // Actual User Email
        // =========================
        Text(
          email,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
        ),

        const SizedBox(height: 20),

        // =========================
        // Email Illustration
        // =========================
        const EmailVerificationHero(),

        const SizedBox(height: 24),

        // =========================
        // Six Digit OTP Field
        // =========================
        EmailCodeField(
          controller: codeController,
          semanticLabel: l10n.codeFieldLabel,
          enabled: !isLoading,
          hasError: errorText != null,
          length: kEmailCodeLength,
          onCompleted: (_) => onVerify(),
        ),

        // =========================
        // Verification Error
        // =========================
        if (errorText != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              errorText!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],

        const SizedBox(height: 28),

        // =========================
        // Verify Email Button
        // =========================
        AppPrimaryButton(
          text: l10n.codeVerify,
          icon: Icons.check_circle_outline_rounded,
          width: double.infinity,
          height: 52,
          isLoading: isLoading,
          onPressed: onVerify,
        ),

        const SizedBox(height: 24),

        // =========================
        // Didn't Receive Code
        // =========================
        Row(
          children: [
            const Expanded(
              child: Divider(color: AppColors.border, thickness: 1.2),
            ),
            Flexible(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  l10n.codeDidntReceive,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: AppColors.border, thickness: 1.2),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // =========================
        // Resend Code + Countdown
        // =========================
        Center(
          child: TextButton(
            onPressed: canResend ? onResend : null,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.darkPurple,
              disabledForegroundColor: AppColors.textSecondary,
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Icon(
                  Icons.refresh_rounded,
                  color: canResend
                      ? AppColors.darkPurple
                      : AppColors.textSecondary,
                  size: 23,
                ),
                Text(
                  l10n.codeResend,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (resendRemaining > 0)
                  Text(
                    '($countdown)',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        // =========================
        // Change Email Address
        // =========================
        Material(
          color: AppColors.lavender,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: isLoading ? null : onChangeEmail,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.send_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l10n.codeChangeEmail,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }
}
