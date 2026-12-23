import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';

/// "€1,249.00" in English, "1 249,00 €" in French.
String formatMoney(int cents, String languageCode, {int decimals = 2}) =>
    NumberFormat.currency(
      locale: languageCode == 'fr' ? 'fr_FR' : 'en_IE',
      symbol: '€',
      decimalDigits: decimals,
    ).format(cents / 100);

/// "+12%", "−18%", "+16.8%"; "+16,8 %" in French.
String formatChange(double change, String languageCode) {
  final rounded = (change * 10).round() / 10;
  final number = NumberFormat.decimalPatternDigits(
    locale: languageCode == 'fr' ? 'fr_FR' : 'en_IE',
    decimalDigits: rounded == rounded.roundToDouble() ? 0 : 1,
  ).format(rounded.abs());
  final sign = rounded > 0
      ? '+'
      : rounded < 0
      ? '−'
      : '';
  return languageCode == 'fr' ? '$sign$number %' : '$sign$number%';
}

/// The dashboard's white, softly raised card.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12022457),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// A rounded square with an icon, at the start of a figure.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    this.size = 42,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: size * 0.58),
    );
  }
}

/// A small rounded label, with an optional icon.
class DashboardPill extends StatelessWidget {
  const DashboardPill({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.darkTeal,
    this.background = AppColors.mint,
    this.shrinkToFit = false,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final Color background;

  /// Shrinks the label when space is short instead of cutting it with "…".
  final bool shrinkToFit;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      overflow: shrinkToFit ? TextOverflow.visible : TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(child: shrinkToFit ? FittedBox(child: text) : text),
        ],
      ),
    );
  }
}

/// Up in teal, down in purple: "↗ +12%".
class ChangePill extends StatelessWidget {
  const ChangePill({super.key, required this.change, this.suffix});

  final double change;

  /// "vs. yesterday", after the figure.
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final up = change >= 0;
    final text = formatChange(change, language);
    return DashboardPill(
      label: suffix == null ? text : '$text $suffix',
      icon: up ? Icons.north_east_rounded : Icons.south_east_rounded,
      color: up ? AppColors.darkTeal : AppColors.darkPurple,
      background: up ? AppColors.mint : AppColors.lavender,
    );
  }
}

/// A section title, with a "View all →" link at the end.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.link,
    this.onLink,
    this.trailing,
  });

  final String title;
  final String? link;
  final VoidCallback? onLink;

  /// Replaces the link, e.g. the chart's period menu.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    // Title on the left, link or menu against the right edge, always. On
    // narrow screens or with large text the title wraps and the link
    // shortens, rather than the link dropping under the title.
    final end = trailing ?? (link == null ? null : _link());
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.sectionHeading.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (end != null) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: end,
            ),
          ],
        ],
      ),
    );
  }

  Widget _link() => TextButton(
    onPressed: onLink,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.darkPurple,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      visualDensity: VisualDensity.compact,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            link!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 3),
        const Icon(Icons.arrow_forward_rounded, size: 15),
      ],
    ),
  );
}

/// [children] in rows of [columns], each row as tall as its tallest cell.
class EqualGrid extends StatelessWidget {
  const EqualGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = 10,
  });

  final int columns;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var start = 0; start < children.length; start += columns) ...[
          if (start > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) SizedBox(width: spacing),
                  Expanded(
                    child: i < children.length
                        ? children[i]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
