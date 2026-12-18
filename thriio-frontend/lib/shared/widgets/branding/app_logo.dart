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
  });

  final double width;
  final bool iconOnly;
  final bool isDarkBackground;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      iconOnly ? AppAssets.logoIcon : AppAssets.logo,

      width: width,

      fit: BoxFit.contain,

      semanticsLabel: AppConstants.appName,

      // Convert only the navy brand name to white.
      // Purple and teal colors remain unchanged.
      colorMapper: isDarkBackground && !iconOnly
          ? const _DarkBackgroundLogoMapper()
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
            color: isDarkBackground ? AppColors.white : AppColors.primary,
            fontSize: 36,
            fontWeight: FontWeight.w800,
          ),
        );
      },
    );
  }
}

class _DarkBackgroundLogoMapper extends ColorMapper {
  const _DarkBackgroundLogoMapper();

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    // Replace only the original navy SVG color.
    if (color == const Color(0xFF022457)) {
      return AppColors.white;
    }

    // Preserve all other original logo colors.
    return color;
  }
}
