import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_colors.dart';

/// Digits in every email code (login, registration, checkout, reset).
const int kEmailCodeLength = 4;

/// Reusable OTP input with one box per digit ([kEmailCodeLength]).
///
/// Uses a single TextField to support:
/// - OTP autofill
/// - Copy and paste
/// - Numeric keyboard
/// - Automatic completion
/// - Error indication
class EmailCodeField extends StatefulWidget {
  const EmailCodeField({
    super.key,
    required this.controller,
    required this.semanticLabel,
    required this.onCompleted,
    this.focusNode,
    this.hasError = false,
    this.enabled = true,
    this.length = kEmailCodeLength,
  }) : assert(length > 0);

  final TextEditingController controller;
  final String semanticLabel;
  final ValueChanged<String> onCompleted;
  final FocusNode? focusNode;
  final bool hasError;
  final bool enabled;
  final int length;

  @override
  State<EmailCodeField> createState() => _EmailCodeFieldState();
}

class _EmailCodeFieldState extends State<EmailCodeField> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _focusNode = widget.focusNode ?? FocusNode();

    widget.controller.addListener(_onChanged);

    _focusNode.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant EmailCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }

    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_onChanged);

      if (oldWidget.focusNode == null) {
        _focusNode.dispose();
      }

      _focusNode = widget.focusNode ?? FocusNode();

      _focusNode.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);

    _focusNode.removeListener(_onChanged);

    if (widget.focusNode == null) {
      _focusNode.dispose();
    }

    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;

    final focused = _focusNode.hasFocus;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double spacing = constraints.maxWidth < 320 ? 6 : 9;

        final double boxWidth =
            (constraints.maxWidth - (spacing * (widget.length - 1))) /
            widget.length;

        final double boxHeight = (boxWidth * 1.12).clamp(46.0, 64.0).toDouble();

        return SizedBox(
          height: boxHeight,
          child: Stack(
            children: [
              // =========================
              // Visible OTP Boxes
              // =========================
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (int index = 0; index < widget.length; index++) ...[
                      if (index > 0) SizedBox(width: spacing),
                      Expanded(
                        child: _DigitBox(
                          digit: index < text.length ? text[index] : '',
                          active:
                              focused &&
                              (index == text.length ||
                                  (index == widget.length - 1 &&
                                      text.length == widget.length)),
                          hasError: widget.hasError,
                          enabled: widget.enabled,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // =========================
              // Actual OTP Input
              // =========================
              Positioned.fill(
                child: Opacity(
                  opacity: 0.011,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    enabled: widget.enabled,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: widget.length,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    showCursor: false,
                    enableSuggestions: false,
                    autocorrect: false,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: widget.semanticLabel,
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: (value) {
                      if (value.length == widget.length) {
                        widget.onCompleted(value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// Individual OTP Digit Box
// ==========================================

class _DigitBox extends StatelessWidget {
  const _DigitBox({
    required this.digit,
    required this.active,
    required this.hasError,
    required this.enabled,
  });

  final String digit;
  final bool active;
  final bool hasError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Color borderColor;

    if (hasError) {
      borderColor = AppColors.error;
    } else if (active) {
      borderColor = AppColors.darkPurple;
    } else {
      borderColor = AppColors.secondary.withValues(alpha: 0.30);
    }

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 150),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? AppColors.surface : AppColors.background,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: borderColor,
          width: active || hasError ? 1.8 : 1.3,
        ),
        boxShadow: [
          if (active && !hasError)
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          digit,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
