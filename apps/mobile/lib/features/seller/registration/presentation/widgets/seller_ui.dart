import '../../../../../shared/widgets/text/fitting_font_size.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/forms/field_pair.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../domain/seller_application.dart';

/// Colours of the seller registration mockups.
class SellerColors {
  SellerColors._();

  static const Color page = Color(0xFFF6F5FD);
  static const Color card = Color(0xFFFFFFFF);
  static const Color title = Color(0xFF1C1760);
  static const Color text = Color(0xFF4B4F6B);
  static const Color muted = Color(0xFF8A8DA6);
  static const Color purple = Color(0xFF6A1BF0);
  static const Color purpleSoft = Color(0xFFEFE8FF);
  static const Color fieldBorder = Color(0xFFD9D4F2);
  static const Color teal = Color(0xFF03C9B5);
  static const Color tealIcon = Color(0xFF0F9E8E);
  static const Color mint = Color(0xFFEDFBF7);
  static const Color mintIcon = Color(0xFF04835F);
  static const Color green = Color(0xFF2E9E4A);
  static const Color greenSoft = Color(0xFFE3F7E8);
  static const Color amber = Color(0xFF8A6100);
  static const Color amberSoft = Color(0xFFFBEFCB);
  static const Color red = Color(0xFFD64545);
  static const Color redSoft = Color(0xFFFDE8E8);
  static const Color navyButton = Color(0xFF06286B);

  static const LinearGradient button = LinearGradient(
    colors: [Color(0xFF8760F8), Color(0xFF4420BF)],
  );
}

class SellerAssets {
  SellerAssets._();

  static const String garageHeader = 'assets/images/seller/garage_header.png';
  static const String verificationHeader =
      'assets/images/seller/verification_header.png';
  static const String statusHeader = 'assets/images/seller/status_header.png';
  static const String underReview = 'assets/images/seller/under_review.png';
  static const String storeTile = 'assets/images/seller/store_tile.png';
  static const String dashboardHero = 'assets/images/seller/dashboard_hero.png';
  static const String addPartHero = 'assets/images/seller/add_part_hero.png';
}

String businessTypeLabel(AppLocalizations l10n, SellerBusinessType type) {
  return switch (type) {
    SellerBusinessType.partsStore => l10n.sellerTypePartsStore,
    SellerBusinessType.garage => l10n.sellerTypeGarage,
    SellerBusinessType.dismantler => l10n.sellerTypeDismantler,
    SellerBusinessType.other => l10n.sellerTypeOther,
  };
}

/// "1.2 MB", "850 KB"
String formatFileSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}

/// Page frame: back button, centred Thriio logo, notifications, then the
/// scrolling content.
class SellerScaffold extends ConsumerWidget {
  const SellerScaffold({
    super.key,
    required this.children,
    this.onBack,
    this.scrollController,
    this.bottomBar,
    this.embedded = false,
  });

  final List<Widget> children;
  final VoidCallback? onBack;
  final ScrollController? scrollController;

  /// Stays under the scrolling content, e.g. the main button of a form.
  final Widget? bottomBar;

  /// Inside a page that already has its own top row.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    void back() {
      if (onBack != null) return onBack!();
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.homeFor(ref.read(currentUserProvider)));
      }
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: SellerColors.page,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  if (!embedded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                      child: Row(
                        children: [
                          _HeaderButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: l10n.back,
                            onPressed: back,
                          ),
                          const Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AppLogo(width: 150),
                              ),
                            ),
                          ),
                          _HeaderButton(
                            icon: Icons.notifications_none_rounded,
                            tooltip: l10n.notifications,
                            onPressed: () =>
                                context.push(AppRoutes.notifications),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    // Not a lazy list: a form only checks the fields that
                    // exist, also those scrolled far away.
                    child: SingleChildScrollView(
                      controller: scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                  if (bottomBar != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                      child: bottomBar,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: SellerColors.card,
        borderRadius: BorderRadius.circular(16),
        elevation: 3,
        shadowColor: SellerColors.purple.withValues(alpha: 0.18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, color: SellerColors.title, size: 25),
          ),
        ),
      ),
    );
  }
}

/// Optional icon + title + subtitle on the left, illustration on the right.
class SellerPageHeader extends StatelessWidget {
  const SellerPageHeader({
    super.key,
    this.icon,
    this.iconColor = SellerColors.purple,
    required this.title,
    required this.subtitle,
    required this.image,
    this.divider = false,
  });

  /// Left of the title; null shows the text alone (Garage Registration).
  final IconData? icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String image;

  /// A thin purple line between the icon and the text (status screen).
  final bool divider;

  /// The pictures are wide; this taller frame trims only their empty left
  /// edge (the wave), so they show larger.
  static const double _imageAspect = 1.85;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final narrow = width < 420;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        // The picture takes a share of the width and never sits under the
        // text. On very narrow screens or with large text it is dropped.
        var showImage = width >= 300 && scale <= 1.3;
        final imageWidth = (width * (narrow ? 0.46 : 0.42)).clamp(140.0, 300.0);
        final gap = narrow ? 12.0 : 18.0;
        // On phones the icon sits above the title, leaving the title the
        // whole width next to the picture.
        final iconBeside = icon != null && !narrow;
        final iconSize = narrow ? 32.0 : 46.0;
        final besideWidth = iconBeside ? iconSize + (divider ? 22 : 10) : 0.0;
        double textWidth() =>
            width - 6 - besideWidth - (showImage ? imageWidth + gap : 0);

        const titleStyle = TextStyle(
          fontFamily: AppTypography.headingFont,
          fontWeight: FontWeight.w800,
          color: SellerColors.title,
          height: 1.15,
        );
        double? fit() => tryFittingFontSize(
          context,
          title,
          titleStyle,
          textWidth(),
          base: narrow ? 24 : 28,
          min: 16,
        );
        var titleSize = fit();
        if (titleSize == null && showImage) {
          // Large text on a phone: the title gets the whole width.
          showImage = false;
          titleSize = fit();
        }
        titleSize ??= 16;

        final text = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null && !iconBeside) ...[
              Icon(icon, size: iconSize, color: iconColor),
              const SizedBox(height: 6),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                style: titleStyle.copyWith(fontSize: titleSize),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: narrow ? 14 : 15.5,
                height: 1.35,
                color: SellerColors.text,
              ),
            ),
          ],
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 0, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (iconBeside) ...[
                Icon(icon, size: iconSize, color: iconColor),
                if (divider)
                  Container(
                    width: 2,
                    height: iconSize + 16,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: SellerColors.purple,
                  )
                else
                  const SizedBox(width: 10),
              ],
              Expanded(child: text),
              if (showImage) ...[
                // Clear space between the text and the picture.
                SizedBox(width: gap),
                ExcludeSemantics(
                  child: SizedBox(
                    width: imageWidth,
                    height: imageWidth / _imageAspect,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        image,
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// White rounded card with a soft shadow.
class SellerCard extends StatelessWidget {
  const SellerCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = SellerColors.card,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEAF8)),
        boxShadow: [
          BoxShadow(
            color: SellerColors.purple.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Numbered steps joined by a line; finished steps show a tick.
class SellerStepper extends StatelessWidget {
  const SellerStepper({super.key, required this.labels, required this.current});

  final List<String> labels;

  /// Zero-based.
  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget dot(int index) {
      final done = index < current;
      final active = index == current;
      return Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done || active ? SellerColors.purple : SellerColors.card,
          border: Border.all(
            color: done || active ? SellerColors.purple : SellerColors.muted,
            width: 1.6,
          ),
        ),
        child: done
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
            : Text(
                '${index + 1}',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: active ? Colors.white : SellerColors.muted,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
      );
    }

    Widget label(int index) => Text(
      labels[index],
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: index == current ? FontWeight.w800 : FontWeight.w600,
        color: index == current
            ? SellerColors.purple
            : index < current
            ? SellerColors.title
            : SellerColors.muted,
      ),
    );

    return Semantics(
      label: l10n.registerStepOf(current + 1, labels.length),
      child: ExcludeSemantics(
        child: SellerCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.only(top: 18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: LinearGradient(
                          colors: [
                            SellerColors.purple,
                            i <= current
                                ? SellerColors.purple
                                : SellerColors.fieldBorder,
                          ],
                          stops: const [0.5, 0.5],
                        ),
                      ),
                    ),
                  ),
                SizedBox(
                  width: 104,
                  child: Column(
                    children: [dot(i), const SizedBox(height: 6), label(i)],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Outlined purple icon, title and an optional subtitle.
class SellerSectionHeader extends StatelessWidget {
  const SellerSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: SellerColors.purple, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: SellerColors.title,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: SellerColors.text,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bold field label. Required fields show the label alone; optional ones
/// add a muted "(optional)" after it.
class SellerFieldLabel extends StatelessWidget {
  const SellerFieldLabel(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (!required)
              TextSpan(
                text: ' ${AppLocalizations.of(context).sellerOptional}',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: SellerColors.muted,
                ),
              ),
          ],
        ),
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: SellerColors.title,
        ),
      ),
    );
  }
}

InputDecoration sellerInputDecoration({required IconData icon, String? hint}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: SellerColors.muted, fontSize: 14.5),
    prefixIcon: Icon(icon, color: SellerColors.purple, size: 22),
    filled: true,
    fillColor: SellerColors.card,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
    errorMaxLines: 3,
    border: border(SellerColors.fieldBorder),
    enabledBorder: border(SellerColors.fieldBorder),
    focusedBorder: border(SellerColors.purple, 1.6),
    errorBorder: border(SellerColors.red),
    focusedErrorBorder: border(SellerColors.red, 1.6),
    disabledBorder: border(SellerColors.fieldBorder.withValues(alpha: 0.6)),
  );
}

/// "−  1  +": a number between two buttons, all three the same height and on
/// one line. An error under the number leaves the buttons where they are.
class SellerQuantityRow extends StatelessWidget {
  const SellerQuantityRow({
    super.key,
    required this.controller,
    required this.onStep,
    required this.style,
    required this.decoration,
    required this.buttonColor,
    required this.iconColor,
    this.fieldKey,
    this.validator,
    this.enabled = true,
    this.size = 48,
    this.gap = 8,
    this.radius = 12,
  });

  final TextEditingController controller;

  /// Called with -1 or 1.
  final ValueChanged<int> onStep;
  final TextStyle style;
  final InputDecoration decoration;
  final Color buttonColor;
  final Color iconColor;
  final Key? fieldKey;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final double size;
  final double gap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Large text needs a taller box; the buttons grow with it.
    final text = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 16);
    final height = math.max(size, text * 1.5 + 12);

    Widget button(IconData icon, String tooltip, int by) => IconButton(
      onPressed: enabled ? () => onStep(by) : null,
      tooltip: tooltip,
      icon: Icon(icon, size: 24),
      style: IconButton.styleFrom(
        foregroundColor: iconColor,
        backgroundColor: buttonColor,
        padding: EdgeInsets.zero,
        fixedSize: Size(size, height),
        minimumSize: Size.zero,
        // Else some platforms shrink the button or pad around it.
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: [
        button(Icons.remove_rounded, l10n.cartDecrease, -1),
        Expanded(
          child: TextFormField(
            key: fieldKey,
            controller: controller,
            enabled: enabled,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            keyboardType: TextInputType.number,
            style: style,
            decoration: decoration.copyWith(
              isDense: true,
              visualDensity: VisualDensity.standard,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              // An empty icon of the buttons' height sets the box's own.
              prefixIcon: const SizedBox.shrink(),
              prefixIconConstraints: BoxConstraints.tightFor(
                width: 0,
                height: height,
              ),
            ),
            validator: validator,
          ),
        ),
        button(Icons.add_rounded, l10n.cartIncrease, 1),
      ],
    );
  }
}

class SellerTextField extends StatelessWidget implements PairableField {
  const SellerTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.hint,
    this.required = false,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.enabled = true,
    this.readOnly = false,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.onChanged,
    this.prefix,
  });

  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  /// Replaces [icon] inside the field, e.g. a phone calling code.
  final Widget? prefix;
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String? hint;
  final bool required;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final bool readOnly;
  final TextInputAction textInputAction;

  @override
  Widget pairLabel(BuildContext context) =>
      SellerFieldLabel(label, required: required);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!FieldLabelScope.labelHidden(context)) pairLabel(context),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          enabled: enabled,
          readOnly: readOnly,
          validator: validator,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          style: const TextStyle(fontSize: 15, color: SellerColors.title),
          decoration: sellerInputDecoration(icon: icon, hint: hint).copyWith(
            fillColor: readOnly ? SellerColors.purpleSoft : null,
            prefixIcon: prefix,
          ),
        ),
      ],
    );
  }
}

class SellerDropdownField<T> extends StatelessWidget implements PairableField {
  const SellerDropdownField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    this.required = false,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final bool required;
  final bool enabled;

  @override
  Widget pairLabel(BuildContext context) =>
      SellerFieldLabel(label, required: required);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!FieldLabelScope.labelHidden(context)) pairLabel(context),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: SellerColors.title,
          ),
          borderRadius: BorderRadius.circular(14),
          dropdownColor: SellerColors.card,
          decoration: sellerInputDecoration(icon: icon),
          // A bare style would fall back to the platform's font.
          style: (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
              .copyWith(fontSize: 15, color: SellerColors.title),
          items: [
            for (final item in values)
              DropdownMenuItem<T>(
                value: item,
                child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: enabled
              ? (selected) {
                  if (selected != null) onChanged(selected);
                }
              : null,
        ),
      ],
    );
  }
}

/// Two fields side by side, input boxes on one line even when a label
/// wraps; stacked on narrow screens / large text.
class SellerFieldRow extends StatelessWidget {
  const SellerFieldRow({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FieldPair(left: left, right: right),
    );
  }
}

/// Purple gradient button, as on every seller screen.
class SellerPrimaryButton extends StatelessWidget {
  const SellerPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.singleLine = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;

  /// Beside another button: the text gets smaller instead of a second line.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final gap = SizedBox(width: singleLine ? 8 : 12);
    final label = Text(
      text,
      textAlign: TextAlign.center,
      maxLines: singleLine ? 1 : null,
      style: const TextStyle(
        fontFamily: AppTypography.headingFont,
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null ? 0.55 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: SellerColors.button,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: SellerColors.purple.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: BorderRadius.circular(18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.4,
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: singleLine ? 10 : 16,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (leadingIcon != null) ...[
                                Icon(leadingIcon, color: Colors.white),
                                gap,
                              ],
                              Flexible(
                                child: singleLine
                                    ? FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: label,
                                      )
                                    : label,
                              ),
                              if (trailingIcon != null) ...[
                                gap,
                                Icon(trailingIcon, color: Colors.white),
                              ],
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SellerOutlineButton extends StatelessWidget {
  const SellerOutlineButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: SellerColors.purple,
        backgroundColor: SellerColors.card,
        minimumSize: const Size.fromHeight(54),
        side: const BorderSide(color: SellerColors.purple, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: AppTypography.headingFont,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}

enum SellerChipTone { green, amber, red, grey }

/// Rounded status chip: "Uploaded", "Pending", "Under Review"...
class SellerStatusChip extends StatelessWidget {
  const SellerStatusChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.large = false,
  });

  final String label;
  final SellerChipTone tone;
  final IconData? icon;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (tone) {
      SellerChipTone.green => (SellerColors.greenSoft, SellerColors.green),
      SellerChipTone.amber => (SellerColors.amberSoft, SellerColors.amber),
      SellerChipTone.red => (SellerColors.redSoft, SellerColors.red),
      SellerChipTone.grey => (SellerColors.purpleSoft, SellerColors.muted),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: large ? 20 : 17, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: foreground == SellerColors.green
                    ? const Color(0xFF1E6B32)
                    : foreground,
                fontSize: large ? 15.5 : 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Square lavender tile with the store illustration, for the business.
class SellerBusinessTile extends StatelessWidget {
  const SellerBusinessTile({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.82,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF1ECFF), Color(0xFFE1F8F4)],
        ),
      ),
      child: Image.asset(
        SellerAssets.storeTile,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const Icon(
          Icons.storefront_rounded,
          color: SellerColors.purple,
          size: 40,
        ),
      ),
    );
  }
}

/// While the application loads.
class SellerLoading extends StatelessWidget {
  const SellerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const SellerScaffold(
      children: [
        SizedBox(
          height: 320,
          child: Center(
            child: CircularProgressIndicator(color: SellerColors.purple),
          ),
        ),
      ],
    );
  }
}

/// The application couldn't be loaded.
class SellerLoadError extends StatelessWidget {
  const SellerLoadError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SellerScaffold(
      children: [
        const SizedBox(height: 80),
        const Icon(
          Icons.cloud_off_rounded,
          size: 56,
          color: SellerColors.muted,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.sellerLoadError,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: SellerColors.title),
        ),
        const SizedBox(height: 18),
        Center(
          child: SizedBox(
            width: 220,
            child: SellerOutlineButton(
              text: l10n.sellerRetry,
              onPressed: onRetry,
            ),
          ),
        ),
      ],
    );
  }
}

/// Small row of an icon and text, as in the business summary cards.
class SellerInfoLine extends StatelessWidget {
  const SellerInfoLine({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: SellerColors.purple),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: SellerColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
