import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cms/utils/components/color/app_color.dart';

final String kAppFontFamily = GoogleFonts.hankenGrotesk().fontFamily!;

/// Hanken Grotesk typography used app-wide.
class AppTextTheme {
  AppTextTheme._();

  static TextTheme get textTheme {
    final base = GoogleFonts.hankenGroteskTextTheme();
    TextStyle s(TextStyle? b, double size, FontWeight w, Color c) =>
        (b ?? const TextStyle()).copyWith(
          fontSize: size,
          fontWeight: w,
          color: c,
        );
    return base.copyWith(
      headlineLarge: s(
        base.headlineLarge,
        28,
        FontWeight.w700,
        AppColorData.primary,
      ),
      headlineMedium: s(
        base.headlineMedium,
        22,
        FontWeight.w700,
        AppColorData.primary,
      ),
      headlineSmall: s(
        base.headlineSmall,
        18,
        FontWeight.w700,
        AppColorData.primary,
      ),
      titleLarge: s(
        base.titleLarge,
        16,
        FontWeight.w700,
        AppColorData.textPrimary,
      ),
      titleMedium: s(
        base.titleMedium,
        14,
        FontWeight.w600,
        AppColorData.textPrimary,
      ),
      titleSmall: s(
        base.titleSmall,
        13,
        FontWeight.w600,
        AppColorData.textPrimary,
      ),
      bodyLarge: s(
        base.bodyLarge,
        14,
        FontWeight.w500,
        AppColorData.textPrimary,
      ),
      bodyMedium: s(
        base.bodyMedium,
        13,
        FontWeight.w500,
        AppColorData.textPrimary,
      ),
      bodySmall: s(
        base.bodySmall,
        12,
        FontWeight.w500,
        AppColorData.textSecondary,
      ),
      labelLarge: s(
        base.labelLarge,
        13,
        FontWeight.w600,
        AppColorData.textPrimary,
      ),
      labelMedium: s(
        base.labelMedium,
        12,
        FontWeight.w600,
        AppColorData.textSecondary,
      ),
      labelSmall: s(
        base.labelSmall,
        11,
        FontWeight.w600,
        AppColorData.textSecondary,
      ),
    );
  }

  /// Quick helper for one-off styles that still use the app font + colours.
  static TextStyle style({
    double size = 13,
    FontWeight weight = FontWeight.w500,
    Color color = AppColorData.textPrimary,
    double? height,
  }) => GoogleFonts.hankenGrotesk(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}
