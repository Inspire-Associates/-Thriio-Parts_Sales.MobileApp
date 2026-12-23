import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../../core/theme/app_colors.dart';
import '../../domain/seller_dashboard.dart';
import 'dashboard_widgets.dart';

/// Bars of sales: a day each for 7 days, a week each for 4 weeks. The best
/// bar is picked at first; a tap picks another and shows its amount.
class SalesChart extends StatefulWidget {
  const SalesChart({
    super.key,
    required this.buckets,
    required this.period,
    required this.semanticLabel,
    this.height = 160,
  });

  final List<SalesBucket> buckets;
  final DashboardPeriod period;

  /// What a screen reader says instead of the bars.
  final String semanticLabel;
  final double height;

  @override
  State<SalesChart> createState() => _SalesChartState();
}

class _SalesChartState extends State<SalesChart> {
  int? _selected;

  @override
  void initState() {
    super.initState();
    _selected = _best();
  }

  @override
  void didUpdateWidget(SalesChart old) {
    super.didUpdateWidget(old);
    if (old.buckets != widget.buckets) _selected = _best();
  }

  /// The highest bar, or none without sales.
  int? _best() {
    int? best;
    var most = 0;
    for (var i = 0; i < widget.buckets.length; i++) {
      if (widget.buckets[i].amountCents > most) {
        most = widget.buckets[i].amountCents;
        best = i;
      }
    }
    return best;
  }

  String _label(DateTime day, String locale) {
    if (widget.period == DashboardPeriod.fourWeeks) {
      return DateFormat.MMMd(locale).format(day);
    }
    // "Mon"; "lun." becomes "Lun".
    final name = DateFormat.E(locale).format(day).replaceAll('.', '');
    return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final language = locale.languageCode;
    final textScaler = MediaQuery.textScalerOf(context);
    final amounts = [for (final bucket in widget.buckets) bucket.amountCents];
    final top = niceChartTop(amounts.fold(0, math.max));
    final axisLabels = [
      for (var i = 0; i <= 4; i++)
        formatMoney((top * i / 4).round(), language, decimals: 0),
    ];
    final axisWidth =
        axisLabels
            .map((label) => _measure(label, textScaler).width)
            .fold(0.0, math.max) +
        8;
    final selected = _selected;

    return Semantics(
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = (constraints.maxWidth - axisWidth) / amounts.length;

          return GestureDetector(
            onTapDown: amounts.isEmpty || slot <= 0
                ? null
                : (details) => setState(() {
                    _selected = ((details.localPosition.dx - axisWidth) / slot)
                        .floor()
                        .clamp(0, amounts.length - 1);
                  }),
            child: CustomPaint(
              size: Size(constraints.maxWidth, widget.height),
              painter: _SalesChartPainter(
                amounts: amounts,
                labels: [
                  for (final bucket in widget.buckets)
                    _label(bucket.start, locale.toLanguageTag()),
                ],
                axisLabels: axisLabels,
                topCents: top,
                axisWidth: axisWidth,
                selected: selected,
                selectedLabel: selected == null
                    ? null
                    : formatMoney(amounts[selected], language),
                textScaler: textScaler,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The chart's top line, in cents: a round amount just above [maxCents],
/// split into 4 even steps (€1,849 -> €2,000). €500 without sales.
int niceChartTop(int maxCents) {
  if (maxCents <= 0) return 50000;
  final step = maxCents / 100 / 4;
  final magnitude = math
      .pow(10, (math.log(step) / math.ln10).floor())
      .toDouble();
  for (final factor in const [1, 2, 2.5, 5, 10]) {
    final nice = factor * magnitude;
    if (nice >= step) return (nice * 4 * 100).round();
  }
  return (10 * magnitude * 4 * 100).round();
}

const TextStyle _axisStyle = TextStyle(
  fontSize: 10,
  color: AppColors.textSecondary,
  fontWeight: FontWeight.w500,
);

TextPainter _measure(String text, TextScaler scaler, [TextStyle? style]) =>
    TextPainter(
      text: TextSpan(text: text, style: style ?? _axisStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();

class _SalesChartPainter extends CustomPainter {
  _SalesChartPainter({
    required this.amounts,
    required this.labels,
    required this.axisLabels,
    required this.topCents,
    required this.axisWidth,
    required this.selected,
    required this.selectedLabel,
    required this.textScaler,
  });

  final List<int> amounts;
  final List<String> labels;
  final List<String> axisLabels;
  final int topCents;
  final double axisWidth;
  final int? selected;
  final String? selectedLabel;
  final TextScaler textScaler;

  static const TextStyle _bubbleStyle = TextStyle(
    fontSize: 11,
    color: AppColors.white,
    fontWeight: FontWeight.w700,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (amounts.isEmpty || size.width <= axisWidth) return;

    final labelHeight = _measure('M', textScaler).height;
    final bubble = selectedLabel == null
        ? null
        : _measure(selectedLabel!, textScaler, _bubbleStyle);
    final top = bubble == null ? labelHeight / 2 : bubble.height + 14;
    final bottom = size.height - labelHeight - 6;
    final height = bottom - top;
    if (height <= 0) return;

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = bottom - height * i / 4;
      canvas.drawLine(Offset(axisWidth, y), Offset(size.width, y), grid);
      final label = _measure(axisLabels[i], textScaler);
      label.paint(
        canvas,
        Offset(axisWidth - 8 - label.width, y - label.height / 2),
      );
    }

    final slot = (size.width - axisWidth) / amounts.length;
    final barWidth = math.min(slot * 0.62, 38.0);
    Offset? peak;
    for (var i = 0; i < amounts.length; i++) {
      final barHeight = (amounts[i] / topCents).clamp(0.0, 1.0) * height;
      final x = axisWidth + i * slot + (slot - barWidth) / 2;
      final isSelected = i == selected;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, bottom - barHeight, barWidth, barHeight),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
        ),
        Paint()
          ..color = isSelected
              ? AppColors.secondary
              : AppColors.secondary.withValues(alpha: 0.32),
      );
      if (isSelected) peak = Offset(x + barWidth / 2, bottom - barHeight);

      if (i < labels.length) {
        final label = _measure(labels[i], textScaler);
        label.paint(
          canvas,
          Offset(axisWidth + i * slot + (slot - label.width) / 2, bottom + 6),
        );
      }
    }

    if (peak != null && bubble != null) {
      canvas.drawCircle(peak, 4.5, Paint()..color = AppColors.white);
      canvas.drawCircle(
        peak,
        4.5,
        Paint()
          ..color = AppColors.darkPurple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final width = bubble.width + 16;
      final left = (peak.dx - width / 2)
          .clamp(axisWidth, math.max(axisWidth, size.width - width))
          .toDouble();
      final rect = Rect.fromLTWH(
        left,
        peak.dy - bubble.height - 14,
        width,
        bubble.height + 6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        Paint()..color = AppColors.darkPurple,
      );
      bubble.paint(canvas, Offset(rect.left + 8, rect.top + 3));
    }
  }

  @override
  bool shouldRepaint(_SalesChartPainter old) =>
      old.selected != selected ||
      old.topCents != topCents ||
      old.axisWidth != axisWidth ||
      old.selectedLabel != selectedLabel ||
      old.textScaler != textScaler ||
      !_same(old.amounts, amounts) ||
      !_same(old.labels, labels);

  static bool _same<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
