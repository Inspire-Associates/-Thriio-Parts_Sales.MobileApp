import 'package:flutter/material.dart';

/// A form field that can hand its label to a [FieldPair], so two fields
/// side by side keep their boxes on one line even when one label wraps.
abstract interface class PairableField implements Widget {
  /// The label as drawn above the field, spacing below included.
  Widget pairLabel(BuildContext context);
}

/// Tells the fields below that [FieldPair] already drew their labels.
class FieldLabelScope extends InheritedWidget {
  const FieldLabelScope({super.key, required super.child});

  static bool labelHidden(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldLabelScope>() != null;

  @override
  bool updateShouldNotify(FieldLabelScope oldWidget) => false;
}

/// Two fields side by side. Their labels share one line, bottom-aligned,
/// so both input boxes start at the same height: "Business Registration
/// Number" may take two lines while "VAT Number" takes one. On narrow
/// screens or with large text the fields stack.
///
/// Labels come from [leftLabel] / [rightLabel], else from a
/// [PairableField]. Without both, the fields keep their own labels.
class FieldPair extends StatelessWidget {
  const FieldPair({
    super.key,
    required this.left,
    required this.right,
    this.leftLabel,
    this.rightLabel,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.spacing = 12,
    this.stackedSpacing = 14,
    this.minRowWidth = 330,
    this.maxTextScale = 1.25,
  });

  final Widget left;
  final Widget right;
  final Widget? leftLabel;
  final Widget? rightLabel;
  final int leftFlex;
  final int rightFlex;

  /// Between the two fields of a row.
  final double spacing;

  /// Between the two fields once stacked.
  final double stackedSpacing;

  /// Narrower than this, the fields stack.
  final double minRowWidth;

  /// Larger text than this, the fields stack.
  final double maxTextScale;

  Widget? _label(BuildContext context, Widget? given, Widget field) =>
      given ?? (field is PairableField ? field.pairLabel(context) : null);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < minRowWidth || scale > maxTextScale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              left,
              SizedBox(height: stackedSpacing),
              right,
            ],
          );
        }

        Widget row(Widget a, Widget b, CrossAxisAlignment align) => Row(
          crossAxisAlignment: align,
          children: [
            Expanded(flex: leftFlex, child: a),
            SizedBox(width: spacing),
            Expanded(flex: rightFlex, child: b),
          ],
        );

        final labelA = _label(context, leftLabel, left);
        final labelB = _label(context, rightLabel, right);
        if (labelA == null || labelB == null) {
          return row(left, right, CrossAxisAlignment.start);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(labelA, labelB, CrossAxisAlignment.end),
            FieldLabelScope(child: row(left, right, CrossAxisAlignment.start)),
          ],
        );
      },
    );
  }
}
