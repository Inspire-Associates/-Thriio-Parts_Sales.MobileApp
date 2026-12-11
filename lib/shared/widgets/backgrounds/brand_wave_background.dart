import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class BrandWaveBackground extends StatelessWidget {
  const BrandWaveBackground({
    super.key,
    required this.child,
    this.darkBackground = true,
    this.waveHeightFactor = 0.22,
  }) : assert(waveHeightFactor > 0 && waveHeightFactor <= 1);

  final Widget child;
  final bool darkBackground;
  final double waveHeightFactor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: darkBackground
                  ? const [
                      AppColors.darkNavy,
                      AppColors.primary,
                      AppColors.darkNavy,
                    ]
                  : const [
                      AppColors.white,
                      AppColors.background,
                      AppColors.lavender,
                    ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: constraints.maxHeight * waveHeightFactor,
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _BrandWavePainter(
                        darkBackground: darkBackground,
                      ),
                    ),
                  ),
                ),
              ),

              // Screen content
              child,
            ],
          ),
        );
      },
    );
  }
}

class _BrandWavePainter extends CustomPainter {
  const _BrandWavePainter({required this.darkBackground});

  final bool darkBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final bounds = Offset.zero & size;

    // Layer 1: Dark purple background wave.
    final purpleBackPath = Path()
      ..moveTo(0, height * 0.22)
      ..cubicTo(
        width * 0.16,
        height * 0.65,
        width * 0.38,
        height * 0.94,
        width * 0.69,
        height,
      )
      ..lineTo(0, height)
      ..close();

    final purpleBackPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          darkBackground ? AppColors.wavePurple : AppColors.lavender,
          AppColors.primary,
        ],
      ).createShader(bounds);

    canvas.drawPath(purpleBackPath, purpleBackPaint);

    // Layer 2: Bright purple foreground wave.
    final purpleFrontPath = Path()
      ..moveTo(0, height * 0.50)
      ..cubicTo(
        width * 0.17,
        height * 0.77,
        width * 0.36,
        height * 0.95,
        width * 0.56,
        height,
      )
      ..lineTo(0, height)
      ..close();

    final purpleFrontPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.secondary,
          AppColors.darkPurple,
          AppColors.wavePurple,
        ],
      ).createShader(bounds);

    canvas.drawPath(purpleFrontPath, purpleFrontPaint);

    // Layer 3: Teal wave rising on the right.
    final tealPath = Path()
      ..moveTo(width * 0.43, height)
      ..cubicTo(
        width * 0.69,
        height * 0.82,
        width * 0.91,
        height * 0.40,
        width,
        height * 0.04,
      )
      ..lineTo(width, height)
      ..close();

    final tealPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [AppColors.accent, AppColors.darkTeal, AppColors.waveTeal],
      ).createShader(bounds);

    canvas.drawPath(tealPath, tealPaint);

    // Layer 4: Dark teal overlay.
    final tealOverlayPath = Path()
      ..moveTo(width * 0.57, height)
      ..cubicTo(
        width * 0.78,
        height * 0.90,
        width * 0.92,
        height * 0.70,
        width,
        height * 0.50,
      )
      ..lineTo(width, height)
      ..close();

    final tealOverlayPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [AppColors.waveTeal, AppColors.darkNavy],
      ).createShader(bounds);

    canvas.drawPath(tealOverlayPath, tealOverlayPaint);
  }

  @override
  bool shouldRepaint(covariant _BrandWavePainter oldDelegate) {
    return oldDelegate.darkBackground != darkBackground;
  }
}
