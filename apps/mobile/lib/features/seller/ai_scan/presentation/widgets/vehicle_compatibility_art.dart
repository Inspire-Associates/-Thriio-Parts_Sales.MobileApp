import 'package:flutter/material.dart';

/// The headlight on a violet wave, at the end of the page's header.
class CompatibilityHeaderArt extends StatelessWidget {
  const CompatibilityHeaderArt({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 166,
    height: 64,
    child: CustomPaint(
      painter: _WavePainter(),
      child: const Align(
        alignment: Alignment(0.86, 1),
        child: Image(
          image: AssetImage('assets/images/ai_analysis/headlight.png'),
          width: 94,
          height: 54,
          fit: BoxFit.contain,
        ),
      ),
    ),
  );
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    final wave = Path()
      ..moveTo(0, h * 0.94)
      ..cubicTo(w * 0.34, h * 0.86, w * 0.34, h * 0.02, w * 0.7, 0)
      ..quadraticBezierTo(w * 0.86, 0, w, h * 0.16)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFDDD6FF), Color(0xFFCDB8FF), Color(0x00E9E0FF)],
          stops: [0, 0.5, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => false;
}
