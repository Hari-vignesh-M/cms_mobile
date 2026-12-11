import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cms/utils/components/color/app_color.dart';

final String kAppFontFamily = GoogleFonts.inter().fontFamily!;

/// Inter typography used app-wide.
class AppTextTheme {
  AppTextTheme._();

  static TextTheme get textTheme {
    final base = GoogleFonts.interTextTheme();
    TextStyle s(TextStyle? b, double size, FontWeight w, Color c) =>
        (b ?? const TextStyle()).copyWith(
          fontSize: size,
          fontWeight: w,
          color: c,
        );
    return base.copyWith(
      headlineLarge: s(
        base.headlineLarge,
        30,
        FontWeight.w700,
        AppColorData.primary,
      ),
      headlineMedium: s(
        base.headlineMedium,
        24,
        FontWeight.w700,
        AppColorData.primary,
      ),
      headlineSmall: s(
        base.headlineSmall,
        20,
        FontWeight.w700,
        AppColorData.primary,
      ),
      titleLarge: s(
        base.titleLarge,
        18,
        FontWeight.w700,
        AppColorData.textPrimary,
      ),
      titleMedium: s(
        base.titleMedium,
        16,
        FontWeight.w600,
        AppColorData.textPrimary,
      ),
      titleSmall: s(
        base.titleSmall,
        15,
        FontWeight.w600,
        AppColorData.textPrimary,
      ),
      bodyLarge: s(
        base.bodyLarge,
        16,
        FontWeight.w500,
        AppColorData.textPrimary,
      ),
      bodyMedium: s(
        base.bodyMedium,
        15,
        FontWeight.w500,
        AppColorData.textPrimary,
      ),
      bodySmall: s(
        base.bodySmall,
        14,
        FontWeight.w500,
        AppColorData.textSecondary,
      ),
      labelLarge: s(
        base.labelLarge,
        15,
        FontWeight.w600,
        AppColorData.textPrimary,
      ),
      labelMedium: s(
        base.labelMedium,
        14,
        FontWeight.w600,
        AppColorData.textSecondary,
      ),
      labelSmall: s(
        base.labelSmall,
        13,
        FontWeight.w600,
        AppColorData.textSecondary,
      ),
    );
  }

  /// Quick helper for one-off styles that still use the app font + colours.
  static TextStyle style({
    double size = 15,
    FontWeight weight = FontWeight.w500,
    Color color = AppColorData.textPrimary,
    double? height,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}
