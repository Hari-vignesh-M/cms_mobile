import 'package:flutter/material.dart';

/// App-wide colour tokens. Every screen reads colours from here so the whole
/// app can be re-themed (e.g. from the Figma palette) in a single file.
class AppColorData {
  AppColorData._();

  // ---- Brand --------------------------------------------------------------
  static const Color primary = Color(0xFF155E75);
  static const Color primaryLight = Color(0xFF0E7490);
  static const Color primarySoft = Color(0xFFE0F1F6);
  static const Color accent = Color(0xFF06B6D4);

  // ---- Surfaces -----------------------------------------------------------
  static const Color white = Colors.white;
  static const Color transparent = Colors.transparent;
  static const Color pageBg = Color(0xFFF2F7F9);
  static const Color border = Color(0xFFDAE6EB);
  static const Color divider = Color(0xFFE4EDF1);
  static const Color shadow = Color(0x14155E75);

  // ---- Text ---------------------------------------------------------------
  static const Color textPrimary = Color(0xFF0F2C36);
  static const Color textSecondary = Color(0xFF4B6672);
  static const Color textHint = Color(0xFF8AA2AD);

  // ---- Semantic -----------------------------------------------------------
  static const Color success = Color(0xFF16A34A);
  static const Color callButton = Color(0xFF599F5A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // ---- Chart / card accents (used to make the dashboard colourful) --------
  static const List<Color> chartPalette = [
    Color(0xFF155E75),
    Color(0xFF06B6D4),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF10B981),
    Color(0xFF8B5CF6),
  ];
}

/// Gradients + per-section accents used by the colourful mobile UI.
class AppGradients {
  AppGradients._();

  static const LinearGradient brand = LinearGradient(
    colors: [Color(0xFF0C4A5E), Color(0xFF155E75), Color(0xFF1A8CAB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// App bar: dark blue-cyan → brand teal → lighter teal, left to right. Horizontal
  /// so the bar and the backdrop behind the rounded sheet line up exactly.
  static const LinearGradient appBar = LinearGradient(
    colors: [Color(0xFF0C4A5E), Color(0xFF155E75), Color(0xFF1A8CAB)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// Filled primary surfaces: buttons, selected tabs/chips, active nav pill.
  static const LinearGradient primary = LinearGradient(
    colors: [Color(0xFF155E75), Color(0xFF1D8FB0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient fill for any accent colour (selected chips, badges).
  static LinearGradient fill(Color c) => c == AppColorData.primary
      ? primary
      : LinearGradient(
          colors: [c, Color.lerp(c, Colors.white, 0.22)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

  static LinearGradient of(Color c) => LinearGradient(
    colors: [c, Color.lerp(c, Colors.white, 0.35)!],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // One accent per section so each tab has its own identity.
  static const Color dashboard = Color(0xFF155E75); // blue-cyan
  static const Color leads = Color(0xFF0EA5E9); // sky
  static const Color demos = Color(0xFFEC4899); // pink
  static const Color followUps = Color(0xFFF59E0B); // amber
}

/// Tokens for the phone UI (taken from the Figma mobile screens).
class MobileUi {
  MobileUi._();

  /// Brand-blue-cyan app bar / selected-tab colour.
  static const Color blue = Color(0xFF155E75);
  static const Color orange = Color(0xFFD97706);
  static const Color idleIcon = Color(0xFF94A3B8);

  // Pastel KPI tile backgrounds.
  static const Color tileLavender = Color(0xFFE0F0F5);
  static const Color tileMint = Color(0xFFE4F5EC);
  static const Color tileLilac = Color(0xFFF1ECFD);
  static const Color tilePeach = Color(0xFFFDEFE4);
  static const Color tileRose = Color(0xFFFDECEF);
  static const Color tilePale = Color(0xFFEDF5F8);
  static const Color tileCoral = Color(0xFFFDEDE6);
}
