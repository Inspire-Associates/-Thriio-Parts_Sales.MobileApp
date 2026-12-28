import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';

/// Colours of the AI analysis mock-up.
abstract final class AiColors {
  static const Color page = Color(0xFFF8F6FF);
  static const Color navy = Color(0xFF0B0A5E);
  static const Color text = Color(0xFF3B3968);
  static const Color violet = Color(0xFF5A00FF);
  static const Color waiting = Color(0xFF5F5D85);
  static const Color green = Color(0xFF0A6B12);
  static const Color greenSoft = Color(0xFFE0FBE0);
  static const Color check = Color(0xFF079A0B);
  static const Color lavender = Color(0xFFF1EDFD);
  static const Color line = Color(0xFFE9E7F3);
}

/// Repeats [builder] from 0 to 1 every [period]; still when the phone has
/// animations turned off.
class _Loop extends StatefulWidget {
  const _Loop({required this.period, required this.builder});

  final Duration period;
  final Widget Function(double t) builder;

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.period,
    // The line's place in the mock-up.
    value: 0.35,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => widget.builder(_controller.value),
    ),
  );
}

/// The progress ring with the part being scanned inside it.
class AiScanRing extends StatelessWidget {
  const AiScanRing({
    super.key,
    required this.size,
    required this.value,
    required this.image,
  });

  final double size;
  final double value;
  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: CustomPaint(painter: _RingPainter(value))),
            // Grid behind the part, brackets and scan line over it.
            Positioned.fill(child: CustomPaint(painter: _GridPainter())),
            SizedBox(
              width: size * 0.78,
              height: size * 0.5,
              child: Image(
                image: image,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.image_outlined,
                  color: AiColors.violet,
                  size: 48,
                ),
              ),
            ),
            Positioned.fill(
              child: _Loop(
                period: const Duration(milliseconds: 2600),
                builder: (t) => CustomPaint(painter: _ScanPainter(t)),
              ),
            ),
            Positioned(
              right: -size * 0.055,
              bottom: size * 0.145,
              child: _AiBadge(width: size * 0.25),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.05;
    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // White glow in the middle, lavender towards the ring.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFE0D3FF), Color(0xFFEDE5FF), Color(0xFFFBFAFF)],
          stops: [0, 0.6, 1],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = const Color(0xFFE0D5FD),
    );

    final sweep = 2 * math.pi * value.clamp(0.0, 1.0);
    if (sweep == 0) return;
    // Strong at both ends of the arc, light in between. The gradient starts
    // a little before the arc: its round cap reaches past the start.
    const lead = 0.12;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-math.pi / 2 - lead);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius),
      lead,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = value >= 1 ? StrokeCap.butt : StrokeCap.round
        ..shader = SweepGradient(
          endAngle: math.min(2 * math.pi, sweep + 2 * lead),
          colors: const [
            AiColors.violet,
            AiColors.violet,
            Color(0xFFA06BFB),
            Color(0xFFC3A6FB),
            Color(0xFF8F4DFC),
            AiColors.violet,
          ],
          stops: const [0, 0.36, 0.44, 0.68, 0.84, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

/// The scanned square, as a part of the ring's size.
Rect _frame(Size size) => Rect.fromLTRB(
  size.width * 0.215,
  size.height * 0.228,
  size.width * 0.79,
  size.height * 0.765,
);

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final frame = _frame(size);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;
    const cells = 7;
    for (var i = 0; i <= cells; i++) {
      final x = frame.left + frame.width * i / cells;
      final y = frame.top + frame.height * i / cells;
      canvas
        ..drawLine(Offset(x, frame.top), Offset(x, frame.bottom), paint)
        ..drawLine(Offset(frame.left, y), Offset(frame.right, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

class _ScanPainter extends CustomPainter {
  _ScanPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = _frame(size);

    // Down and up again over the part.
    final travel = (1 - math.cos(t * 2 * math.pi)) / 2;
    final y = size.height * (0.32 + 0.37 * travel);
    final glow = Rect.fromLTRB(
      size.width * 0.13,
      y - size.height * 0.075,
      size.width * 0.87,
      y + size.height * 0.03,
    );
    canvas.drawOval(
      glow,
      Paint()
        ..color = AiColors.violet.withValues(alpha: 0.42)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.03),
    );
    final line = Rect.fromLTRB(
      size.width * 0.1,
      y - 0.9,
      size.width * 0.9,
      y + 0.9,
    );
    canvas.drawRect(
      line,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x00B48CFF),
            Color(0xFFC9A8FF),
            Colors.white,
            Color(0xFFC9A8FF),
            Color(0x00B48CFF),
          ],
          stops: [0, 0.2, 0.5, 0.8, 1],
        ).createShader(line),
    );

    // White corner brackets.
    final arm = size.width * 0.078;
    const r = Radius.circular(9);
    final path = Path()
      ..moveTo(frame.left, frame.top + arm)
      ..lineTo(frame.left, frame.top + 9)
      ..arcToPoint(Offset(frame.left + 9, frame.top), radius: r)
      ..lineTo(frame.left + arm, frame.top)
      ..moveTo(frame.right - arm, frame.top)
      ..lineTo(frame.right - 9, frame.top)
      ..arcToPoint(Offset(frame.right, frame.top + 9), radius: r)
      ..lineTo(frame.right, frame.top + arm)
      ..moveTo(frame.right, frame.bottom - arm)
      ..lineTo(frame.right, frame.bottom - 9)
      ..arcToPoint(Offset(frame.right - 9, frame.bottom), radius: r)
      ..lineTo(frame.right - arm, frame.bottom)
      ..moveTo(frame.left + arm, frame.bottom)
      ..lineTo(frame.left + 9, frame.bottom)
      ..arcToPoint(Offset(frame.left, frame.bottom - 9), radius: r)
      ..lineTo(frame.left, frame.bottom - arm);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.t != t;
}

/// The "AI ✦" pill on the edge of the ring.
class _AiBadge extends StatelessWidget {
  const _AiBadge({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 0.69;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: Colors.white, width: 2.5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA94BF7), Color(0xFF6A1BE8), Color(0xFF4A0BD0)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x405A00FF),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Align(
            alignment: const Alignment(-0.25, 0.35),
            child: Text(
              'AI',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: AppTypography.headingFont,
                color: Colors.white,
                fontSize: width * 0.34,
                height: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.62, -0.55),
            child: Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: width * 0.27,
            ),
          ),
        ],
      ),
    );
  }
}

/// The soft lavender ribbons behind the ring, on both sides of the screen.
class AiWaves extends StatelessWidget {
  const AiWaves({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _WavesPainter());
}

class _WavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    Paint fade(Rect rect, Alignment from, Alignment to) => Paint()
      ..shader = LinearGradient(
        begin: from,
        end: to,
        colors: const [Color(0xFFDACBFB), Color(0x00E9DFFF)],
      ).createShader(rect);

    // Each ribbon ends behind the ring, however wide the screen is.
    final l = math.max(0.0, w / 2 - h * 0.45);
    final left = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(l * 0.5, h * 0.42, l * 0.4, h * 0.69, l, h * 0.69)
      ..lineTo(l, h * 0.77)
      ..cubicTo(l * 0.45, h * 0.82, l * 0.2, h * 0.70, 0, h * 0.62)
      ..close();
    canvas.drawPath(
      left,
      fade(
        Rect.fromLTRB(0, h * 0.42, l, h * 0.8),
        Alignment.bottomRight,
        Alignment.topLeft,
      ),
    );

    final right = Path()
      ..moveTo(w, h * 0.13)
      ..cubicTo(w - l * 0.45, h * 0.13, w - l * 0.4, h * 0.40, w - l, h * 0.40)
      ..lineTo(w - l, h * 0.53)
      ..cubicTo(w - l * 0.3, h * 0.57, w - l * 0.27, h * 0.36, w, h * 0.33)
      ..close();
    canvas.drawPath(
      right,
      fade(
        Rect.fromLTRB(w - l, h * 0.13, w, h * 0.55),
        Alignment.bottomLeft,
        Alignment.topRight,
      ),
    );
  }

  @override
  bool shouldRepaint(_WavesPainter old) => false;
}

/// The outlined "AI" chip next to the title.
class AiChipIcon extends StatelessWidget {
  const AiChipIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _ChipPainter(),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            'AI',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: AppTypography.headingFont,
              color: AiColors.violet,
              fontSize: size * 0.38,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
  );
}

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.055
      ..strokeCap = StrokeCap.round
      ..color = AiColors.violet;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(s * 0.15, s * 0.15, s * 0.85, s * 0.85),
        Radius.circular(s * 0.16),
      ),
      paint,
    );
    for (final at in const [0.32, 0.44, 0.56, 0.68]) {
      final p = s * at;
      final (near, far) = (s * 0.03, s * 0.97);
      canvas
        ..drawLine(Offset(p, near), Offset(p, s * 0.13), paint)
        ..drawLine(Offset(p, s * 0.87), Offset(p, far), paint)
        ..drawLine(Offset(near, p), Offset(s * 0.13, p), paint)
        ..drawLine(Offset(s * 0.87, p), Offset(far, p), paint);
    }
  }

  @override
  bool shouldRepaint(_ChipPainter old) => false;
}

/// A ring of dots, one bright dot running around.
class DottedSpinner extends StatelessWidget {
  const DottedSpinner({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: _Loop(
      period: const Duration(milliseconds: 1100),
      builder: (t) => CustomPaint(painter: _DotsPainter(t)),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const dots = 10;
    final head = (t * dots).floor();
    final radius = size.width * 0.42;
    for (var i = 0; i < dots; i++) {
      final behind = (head - i) % dots;
      final angle = 2 * math.pi * i / dots - math.pi / 2;
      canvas.drawCircle(
        size.center(Offset(math.cos(angle), math.sin(angle)) * radius),
        size.width * 0.08,
        Paint()..color = AiColors.violet.withValues(alpha: 1 - 0.07 * behind),
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.t != t;
}
