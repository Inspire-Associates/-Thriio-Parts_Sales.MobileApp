import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.width = 240,
    this.iconOnly = false,
    this.isDarkBackground = false,
    this.nameColor,
  });

  final double width;
  final bool iconOnly;
  final bool isDarkBackground;

  /// Colour of the brand name: navy unless set, white on a dark background.
  final Color? nameColor;

  @override
  Widget build(BuildContext context) {
    final nameColor =
        this.nameColor ?? (isDarkBackground ? AppColors.white : null);
    return SvgPicture.asset(
      iconOnly ? AppAssets.logoIcon : AppAssets.logo,

      width: width,

      fit: BoxFit.contain,

      semanticsLabel: AppConstants.appName,

      // Recolour only the navy brand name.
      // Purple and teal colors remain unchanged.
      colorMapper: nameColor != null && !iconOnly
          ? _NameColorMapper(nameColor)
          : null,

      placeholderBuilder: (context) {
        return SizedBox(
          width: width,
          height: iconOnly ? width : width * 0.31282,
        );
      },

      errorBuilder: (context, error, stackTrace) {
        return Text(
          AppConstants.appName,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: nameColor ?? AppColors.primary,
            fontSize: 36,
            fontWeight: FontWeight.w800,
          ),
        );
      },
    );
  }
}

class _NameColorMapper extends ColorMapper {
  const _NameColorMapper(this.nameColor);

  final Color nameColor;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    // Replace only the original navy SVG color.
    if (color == const Color(0xFF022457)) {
      return nameColor;
    }

    // Preserve all other original logo colors.
    return color;
  }

  // Equal mappers share the cached picture.
  @override
  bool operator ==(Object other) =>
      other is _NameColorMapper && other.nameColor == nameColor;

  @override
  int get hashCode => nameColor.hashCode;
}
