import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LightBrandWave extends StatelessWidget {
  const LightBrandWave({super.key, this.height = 100});

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: double.infinity,
          height: height,

          child: CustomPaint(painter: _LightBrandWavePainter()),
        ),
      ),
    );
  }
}

class _LightBrandWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    // ==========================================
    // Light purple background wave
    // ==========================================

    final Path lightPurplePath = Path()
      ..moveTo(0, height * 0.14)
      ..cubicTo(
        width * 0.25,
        height * 0.32,
        width * 0.48,
        height * 1.02,
        width * 0.78,
        height,
      )
      ..lineTo(0, height)
      ..close();

    final Paint lightPurplePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,

        colors: [
          AppColors.secondary.withValues(alpha: 0.72),
          AppColors.lavender,
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(lightPurplePath, lightPurplePaint);

    // ==========================================
    // Main purple wave
    // ==========================================

    final Path purplePath = Path()
      ..moveTo(0, height * 0.55)
      ..cubicTo(
        width * 0.30,
        height * 0.28,
        width * 0.43,
        height * 0.95,
        width * 0.75,
        height,
      )
      ..lineTo(0, height)
      ..close();

    final Paint purplePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.darkPurple, AppColors.secondary],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(purplePath, purplePaint);

    // ==========================================
    // Teal wave
    // ==========================================

    final Path tealPath = Path()
      ..moveTo(width * 0.42, height)
      ..cubicTo(
        width * 0.68,
        height * 0.88,
        width * 0.82,
        height * 0.35,
        width,
        0,
      )
      ..lineTo(width, height)
      ..close();

    final Paint tealPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.mint, AppColors.accent],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(tealPath, tealPaint);

    // ==========================================
    // Dark teal foreground wave
    // ==========================================

    final Path darkTealPath = Path()
      ..moveTo(width * 0.62, height)
      ..quadraticBezierTo(width * 0.84, height * 0.86, width, height * 0.48)
      ..lineTo(width, height)
      ..close();

    final Paint darkTealPaint = Paint()..color = AppColors.darkTeal;

    canvas.drawPath(darkTealPath, darkTealPaint);
  }

  @override
  bool shouldRepaint(covariant _LightBrandWavePainter oldDelegate) {
    return false;
  }
}
