import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Thriio's type system: Manrope for headings, Inter for everything else.
///
/// Both fonts are bundled in `assets/fonts/`. Sizes are the mobile
/// equivalents of the brand's typography sheet.
///
/// In screens, prefer `Theme.of(context).textTheme` or the styles below.
/// Inter is the app's default font, so a plain `TextStyle` already uses it;
/// only headings need [headingFont].
class AppTypography {
  AppTypography._();

  static const String headingFont = 'Manrope';
  static const String bodyFont = 'Inter';

  /// Hero heading: Manrope ExtraBold.
  static const TextStyle hero = TextStyle(
    fontFamily: headingFont,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.textPrimary,
  );

  /// Page heading: Manrope Bold.
  static const TextStyle pageHeading = TextStyle(
    fontFamily: headingFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Section heading: Manrope Bold.
  static const TextStyle sectionHeading = TextStyle(
    fontFamily: headingFont,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  /// Card heading: Inter SemiBold.
  static const TextStyle cardHeading = TextStyle(
    fontFamily: bodyFont,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Navigation and menu items: Inter Medium.
  static const TextStyle navigation = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  /// Body text: Inter Regular.
  static const TextStyle body = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textBody,
  );

  /// Button text: Inter SemiBold.
  static const TextStyle button = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  /// Supporting text: Inter Regular.
  static const TextStyle supporting = TextStyle(
    fontFamily: bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextTheme get textTheme => TextTheme(
    displayLarge: hero,
    displayMedium: hero,
    displaySmall: hero.copyWith(fontSize: 28),
    headlineLarge: hero,
    headlineMedium: pageHeading,
    headlineSmall: pageHeading.copyWith(fontSize: 22),
    titleLarge: sectionHeading,
    titleMedium: cardHeading,
    titleSmall: cardHeading.copyWith(fontSize: 15),
    bodyLarge: body,
    bodyMedium: body.copyWith(fontSize: 14),
    bodySmall: supporting.copyWith(fontSize: 12),
    labelLarge: button.copyWith(fontSize: 14),
    labelMedium: navigation.copyWith(fontSize: 12),
    labelSmall: navigation.copyWith(fontSize: 11),
  );
}
