import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class AnimatedLoadingDots extends StatefulWidget {
  const AnimatedLoadingDots({
    super.key,
    this.dotSize = 14,
    this.spacing = 9,
    this.animationDuration = const Duration(milliseconds: 1200),
    this.colors = const [
      AppColors.secondary,
      AppColors.accent,
      AppColors.secondary,
    ],
  }) : assert(dotSize > 0),
       assert(spacing >= 0);

  final double dotSize;
  final double spacing;
  final Duration animationDuration;
  final List<Color> colors;

  @override
  State<AnimatedLoadingDots> createState() => _AnimatedLoadingDotsState();
}

class _AnimatedLoadingDotsState extends State<AnimatedLoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final bool reduceMotion = MediaQuery.of(context).disableAnimations;

    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedLoadingDots oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;

      if (_controller.isAnimating) {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;

    // Validate the colors at runtime instead of
    // inside the constant constructor.
    final List<Color> dotColors = widget.colors.isNotEmpty
        ? widget.colors
        : const [AppColors.secondary, AppColors.accent, AppColors.secondary];

    return ExcludeSemantics(
      child: SizedBox(
        height: widget.dotSize * 2.2,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,

              children: List.generate(dotColors.length, (index) {
                final double phase =
                    (_controller.value * 2 * math.pi) - (index * math.pi / 2);

                final double wave = reduceMotion
                    ? 0.0
                    : (math.sin(phase) + 1) / 2;

                return Padding(
                  padding: EdgeInsets.only(
                    right: index == dotColors.length - 1 ? 0 : widget.spacing,
                  ),

                  child: Transform.translate(
                    offset: Offset(0, -wave * 4),

                    child: Transform.scale(
                      scale: 1.0 + (wave * 0.12),

                      child: Opacity(
                        opacity: 1.0 - (wave * 0.18),

                        child: Container(
                          width: widget.dotSize,
                          height: widget.dotSize,

                          decoration: BoxDecoration(
                            color: dotColors[index],
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
