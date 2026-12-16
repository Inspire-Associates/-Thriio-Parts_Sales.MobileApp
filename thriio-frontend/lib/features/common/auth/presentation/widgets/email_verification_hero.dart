import 'package:flutter/material.dart';

import '../../../../../core/constants/auth_assets.dart';
import '../../../../../core/theme/app_colors.dart';

/// Illustration above the 6-digit code boxes.
///
/// Shows [AuthAssets.emailVerificationHero] if that image is added;
/// otherwise draws a branded envelope in Flutter. No brake parts or tyres.
class EmailVerificationHero extends StatelessWidget {
  const EmailVerificationHero({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double height = (constraints.maxWidth * 0.66)
              .clamp(150.0, 260.0)
              .toDouble();

          return SizedBox(
            width: double.infinity,
            height: height,
            child: Image.asset(
              AuthAssets.emailVerificationHero,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const CustomPaint(
                painter: _VerificationIllustrationPainter(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VerificationIllustrationPainter extends CustomPainter {
  const _VerificationIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(size.width / 340, size.height / 220);

    final paint = Paint()..isAntiAlias = true;

    // =========================
    // Background Circle
    // =========================
    paint.color = AppColors.lavender;

    canvas.drawCircle(const Offset(170, 112), 100, paint);

    // =========================
    // Purple Decorative Wave
    // =========================
    final purpleWave = Path()
      ..moveTo(-10, 175)
      ..cubicTo(75, 65, 165, 170, 350, 67);

    paint
      ..color = AppColors.secondary.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;

    canvas.drawPath(purpleWave, paint);

    // =========================
    // Teal Decorative Wave
    // =========================
    final tealWave = Path()
      ..moveTo(-10, 195)
      ..cubicTo(85, 95, 230, 182, 350, 90);

    paint
      ..color = AppColors.accent
      ..strokeWidth = 8;

    canvas.drawPath(tealWave, paint);

    paint.style = PaintingStyle.fill;

    // =========================
    // Ground Shadow
    // =========================
    paint.color = AppColors.primary.withValues(alpha: 0.08);

    canvas.drawOval(const Rect.fromLTWH(60, 195, 220, 17), paint);

    // =========================
    // Envelope Back
    // =========================
    paint.color = AppColors.darkPurple;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(85, 85, 170, 112),
        const Radius.circular(12),
      ),
      paint,
    );

    // =========================
    // White Email Letter
    // =========================
    final letter = RRect.fromRectAndRadius(
      const Rect.fromLTWH(100, 38, 140, 125),
      const Radius.circular(13),
    );

    paint.color = AppColors.white;

    canvas.drawRRect(letter, paint);

    // Email symbol on letter
    paint
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(140, 58, 60, 41),
        const Radius.circular(5),
      ),
      paint,
    );

    final emailIcon = Path()
      ..moveTo(142, 61)
      ..lineTo(170, 82)
      ..lineTo(198, 61);

    canvas.drawPath(emailIcon, paint);

    paint.style = PaintingStyle.fill;

    // =========================
    // Envelope Front
    // =========================
    final envelopeFront = Path()
      ..moveTo(85, 92)
      ..lineTo(170, 148)
      ..lineTo(255, 92)
      ..lineTo(255, 185)
      ..quadraticBezierTo(255, 197, 243, 197)
      ..lineTo(97, 197)
      ..quadraticBezierTo(85, 197, 85, 185)
      ..close();

    paint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.secondary, AppColors.darkPurple],
    ).createShader(const Rect.fromLTWH(85, 92, 170, 105));

    canvas.drawPath(envelopeFront, paint);

    paint.shader = null;

    // Front fold
    final envelopeFold = Path()
      ..moveTo(86, 190)
      ..lineTo(170, 130)
      ..lineTo(254, 190)
      ..quadraticBezierTo(250, 197, 243, 197)
      ..lineTo(97, 197)
      ..close();

    paint.color = AppColors.secondary;

    canvas.drawPath(envelopeFold, paint);

    // =========================
    // Verification Badge
    // =========================
    paint.color = AppColors.accent;

    canvas.drawCircle(const Offset(232, 43), 25, paint);

    paint
      ..color = AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final check = Path()
      ..moveTo(221, 43)
      ..lineTo(229, 51)
      ..lineTo(244, 35);

    canvas.drawPath(check, paint);

    // =========================
    // Decorative Accent Lines
    // =========================
    paint
      ..color = AppColors.secondary
      ..strokeWidth = 5;

    canvas.drawLine(const Offset(83, 39), const Offset(73, 25), paint);

    canvas.drawLine(const Offset(71, 55), const Offset(55, 50), paint);

    canvas.drawLine(const Offset(99, 30), const Offset(96, 15), paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VerificationIllustrationPainter oldDelegate) {
    return false;
  }
}
