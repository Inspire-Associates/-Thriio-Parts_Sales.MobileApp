import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../registration/presentation/widgets/seller_ui.dart'
    show SellerColors;
import 'ai_analysis_art.dart';
import 'ai_results_widgets.dart';

/// The fields of the screens where the seller corrects what the AI found.

/// [good] is on green.
InputDecoration aiFieldDecoration({
  String? hint,
  Widget? prefix,
  Widget? suffix,
  bool good = false,
}) {
  OutlineInputBorder border(Color color, [double width = 1.1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: color, width: width),
      );
  final line = good ? const Color(0xFFB4E8BB) : const Color(0xFFD5D0EE);
  const tight = BoxConstraints(minWidth: 34, minHeight: 24);
  return InputDecoration(
    hintText: hint,
    hintMaxLines: 1,
    hintStyle: aiValueStyle.copyWith(color: AiColors.waiting),
    prefixIcon: prefix == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(left: 10, right: 5),
            child: prefix,
          ),
    prefixIconConstraints: tight,
    suffixIcon: suffix,
    suffixIconConstraints: tight,
    filled: true,
    fillColor: good ? const Color(0xFFEAFDEC) : Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
    errorMaxLines: 3,
    border: border(line),
    enabledBorder: border(line),
    focusedBorder: border(AiColors.violet, 1.6),
    errorBorder: border(SellerColors.red),
    focusedErrorBorder: border(SellerColors.red, 1.6),
  );
}

/// A short text, without line breaks.
class AiTextField extends StatelessWidget {
  const AiTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.validator,
    this.capitalization = TextCapitalization.none,
    this.action = TextInputAction.next,
    this.keyboard = TextInputType.text,
    this.maxLines = 1,
    this.onChanged,
    this.prefix,
  });

  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String> validator;
  final TextCapitalization capitalization;
  final TextInputAction action;
  final TextInputType keyboard;

  /// Grows up to this when the text is longer than the field.
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    onChanged: onChanged,
    keyboardType: keyboard,
    minLines: 1,
    maxLines: maxLines,
    inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
    textCapitalization: capitalization,
    textInputAction: action,
    style: aiValueStyle,
    decoration: aiFieldDecoration(hint: hint, prefix: prefix),
  );
}

/// An icon and a label beside the field; above it on small phones and with
/// large text.
class AiFieldRow extends StatelessWidget {
  const AiFieldRow({
    super.key,
    required this.icon,
    required this.label,
    this.optional = false,
    required this.child,
  });

  final IconData icon;
  final String label;
  final bool optional;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _row(
      context,
      beside:
          constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
          315,
    ),
  );

  Widget _row(BuildContext context, {required bool beside}) {
    final name = Row(
      children: [
        Icon(icon, color: AiColors.violet, size: 23),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (optional)
                  TextSpan(
                    text: ' ${AppLocalizations.of(context).sellerOptional}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
              ],
            ),
            style: aiValueStyle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
    if (!beside) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [name, child],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 38,
          child: ConstrainedBox(
            // As high as a field, to stay on its line when an error or a
            // longer text makes it grow.
            constraints: const BoxConstraints(minHeight: 44),
            child: name,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(flex: 58, child: child),
      ],
    );
  }
}
