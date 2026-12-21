import 'package:flutter/widgets.dart';

/// Largest font size, from [base] down to [min] by half points, at which
/// the longest word of [text] fits in [maxWidth], so words wrap whole and
/// are never cut ("Verificatio-n"). Measured as a Text widget draws it:
/// the inherited style and the text scale included. [min] when nothing
/// fits (see [tryFittingFontSize]).
double fittingFontSize(
  BuildContext context,
  String text,
  TextStyle style,
  double maxWidth, {
  required double base,
  required double min,
}) =>
    tryFittingFontSize(context, text, style, maxWidth, base: base, min: min) ??
    min;

/// [fittingFontSize], but null when the longest word doesn't fit even at
/// [min].
double? tryFittingFontSize(
  BuildContext context,
  String text,
  TextStyle style,
  double maxWidth, {
  required double base,
  required double min,
}) {
  final words = text.split(RegExp(r'\s+'));
  final scaler = MediaQuery.textScalerOf(context);
  final merged = DefaultTextStyle.of(context).style.merge(style);
  final direction = Directionality.of(context);

  for (var size = base; size >= min; size -= 0.5) {
    final fits = words.every((word) {
      final painter = TextPainter(
        text: TextSpan(
          text: word,
          style: merged.copyWith(fontSize: size),
        ),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width <= maxWidth;
    });
    if (fits) return size;
  }
  return null;
}
