import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../domain/ai_identification.dart';
import 'ai_analysis_art.dart';
import 'ai_results_widgets.dart';

/// From the lowest to the highest price. The marker is dragged, or the bar
/// tapped, to choose another one; a dot stays on the recommended price.
class PriceRangeBar extends StatelessWidget {
  const PriceRangeBar({
    super.key,
    required this.price,
    required this.cents,
    required this.money,
    required this.onChanged,
  });

  final PriceSuggestion price;

  /// The chosen price.
  final int cents;

  /// Writes a price.
  final String Function(int cents) money;

  final ValueChanged<int> onChanged;

  /// Room for the marker at both ends of the bar.
  static const _inset = 16.0;

  void _choose(int cents) {
    if (cents != this.cents) onChanged(cents);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = price.positionOf(cents);
    final higher = (cents + price.stepCents).clamp(
      price.lowestCents,
      price.highestCents,
    );
    final lower = (cents - price.stepCents).clamp(
      price.lowestCents,
      price.highestCents,
    );
    Widget end(String price, String name) => MergeSemantics(
      child: Column(
        children: [
          Text(
            price,
            style: aiValueStyle.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            '($name)',
            style: aiValueStyle.copyWith(color: AiColors.text, fontSize: 13),
          ),
        ],
      ),
    );

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            void moveTo(Offset point) => _choose(
              price.priceAt(
                (point.dx - _inset) / (constraints.maxWidth - 2 * _inset),
              ),
            );
            return Semantics(
              slider: true,
              label: l10n.priceRange,
              value: money(cents),
              increasedValue: money(higher),
              decreasedValue: money(lower),
              onIncrease: () => _choose(higher),
              onDecrease: () => _choose(lower),
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => moveTo(details.localPosition),
                onHorizontalDragStart: (details) =>
                    moveTo(details.localPosition),
                onHorizontalDragUpdate: (details) =>
                    moveTo(details.localPosition),
                child: Column(
                  children: [
                    // Never past the card's edges; the arrow below stays on the marker.
                    Align(
                      alignment: Alignment(position * 2 - 1, 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AiColors.violet,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          money(cents),
                          style: aiHeadingStyle.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    CustomPaint(
                      size: const Size(double.infinity, 36),
                      painter: _RangePainter(
                        position,
                        price.positionOf(price.suggestedCents),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            end(money(price.lowestCents), l10n.priceLow),
            Expanded(
              child: Text(
                cents == price.suggestedCents
                    ? '(${l10n.priceRecommended})'
                    : '(${l10n.priceYours})',
                textAlign: TextAlign.center,
                style: aiValueStyle.copyWith(
                  color: AiColors.violet,
                  fontSize: 13,
                ),
              ),
            ),
            end(money(price.highestCents), l10n.priceHigh),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.priceDragHint,
          textAlign: TextAlign.center,
          style: aiValueStyle.copyWith(color: AiColors.waiting, fontSize: 13),
        ),
      ],
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.position, this.recommended);

  final double position;
  final double recommended;

  @override
  void paint(Canvas canvas, Size size) {
    const start = Color(0xFF14D3B8);
    const end = Color(0xFFA32BF5);
    const inset = PriceRangeBar._inset;
    final y = size.height - 16;
    final (left, right) = (inset, size.width - inset);
    final x = left + (right - left) * position;

    canvas
      ..drawPath(
        Path()..addPolygon([
          Offset(x - 6, 0),
          Offset(x + 6, 0),
          Offset(x, 6),
        ], true),
        Paint()..color = AiColors.violet,
      )
      ..drawLine(
        Offset(left, y),
        Offset(right, y),
        Paint()
          ..strokeWidth = 5
          ..shader = const LinearGradient(
            colors: [start, Color(0xFF2B4BFF), AiColors.violet, end],
          ).createShader(Rect.fromLTRB(left, y - 3, right, y + 3)),
      )
      ..drawCircle(Offset(left, y), 6.5, Paint()..color = start)
      ..drawCircle(Offset(right, y), 6.5, Paint()..color = end)
      ..drawCircle(
        Offset(left + (right - left) * recommended, y),
        4.5,
        Paint()..color = AiColors.navy,
      )
      ..drawCircle(Offset(x, y), 10, Paint()..color = AiColors.violet)
      ..drawCircle(Offset(x, y), 8, Paint()..color = Colors.white)
      ..drawCircle(Offset(x, y), 6, Paint()..color = AiColors.violet);
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.position != position || old.recommended != recommended;
}
