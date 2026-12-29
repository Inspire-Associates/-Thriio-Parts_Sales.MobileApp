import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import 'ai_analysis_art.dart';

/// The pages of adding a part with the AI, in order.
enum AiAddStep { photos, analysis, review, packaging, publish }

/// Where the seller is: a circle for each step, filled up to this one.
class AiStepBar extends StatelessWidget {
  const AiStepBar(this.step, {super.key, this.progress});

  final AiAddStep step;

  /// From 0 to 1, in the circle of [step] in place of its icon.
  final double? progress;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String name(AiAddStep step) => switch (step) {
      AiAddStep.photos => l10n.aiStepPhotos,
      AiAddStep.analysis => l10n.aiStepAnalysis,
      AiAddStep.review => l10n.aiStepReview,
      AiAddStep.packaging => l10n.aiStepPackaging,
      AiAddStep.publish => l10n.aiStepPublish,
    };
    const steps = AiAddStep.values;

    return Semantics(
      label: l10n.aiStepLabel(step.index + 1, steps.length, name(step)),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in steps)
            Expanded(
              child: Column(
                spacing: 5,
                children: [
                  Row(
                    children: [
                      _line(visible: item != steps.first),
                      _circle(item),
                      _line(visible: item != steps.last),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name(item),
                        maxLines: 1,
                        style: TextStyle(
                          color: item == step
                              ? AiColors.violet
                              : AiColors.waiting,
                          fontSize: 12.5,
                          letterSpacing: -0.1,
                          fontWeight: item == step
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _line({required bool visible}) => Expanded(
    child: visible
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: CustomPaint(size: Size.fromHeight(2), painter: _Dashes()),
          )
        : const SizedBox.shrink(),
  );

  Widget _circle(AiAddStep item) {
    if (item == step && progress != null) return _percent(progress!);
    final reached = item.index <= step.index;
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: reached ? AiColors.violet : Colors.white,
        border: reached ? null : Border.all(color: AiColors.line, width: 1.2),
      ),
      child: Icon(
        switch (item) {
          AiAddStep.photos => Icons.add_photo_alternate_outlined,
          AiAddStep.analysis => Icons.auto_awesome_outlined,
          AiAddStep.review => Icons.checklist_rounded,
          AiAddStep.packaging => Icons.inventory_2_outlined,
          AiAddStep.publish => Icons.cloud_upload_outlined,
        },
        color: reached ? Colors.white : AiColors.waiting,
        size: 22,
      ),
    );
  }

  Widget _percent(double value) => SizedBox.square(
    dimension: _size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CircularProgressIndicator(
            value: value.clamp(0.0, 1.0),
            strokeWidth: 4,
            strokeAlign: BorderSide.strokeAlignInside,
            color: AiColors.violet,
            backgroundColor: const Color(0xFFD6D3EC),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(7),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${(value.clamp(0.0, 1.0) * 100).floor()}%',
              style: const TextStyle(
                color: AiColors.violet,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AiColors.waiting.withValues(alpha: 0.6)
      ..strokeWidth = 1.4;
    for (var x = 0.0; x + 3 <= size.width; x += 5.5) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(x + 3, size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Dashes oldDelegate) => false;
}
