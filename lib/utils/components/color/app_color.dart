import 'package:flutter/material.dart';

/// App-wide colour tokens. Every screen reads colours from here so the whole
/// app can be re-themed (e.g. from the Figma palette) in a single file.
class AppColorData {
  AppColorData._();

  // ---- Brand --------------------------------------------------------------
  static const Color primary = Color(0xFF1E1B4B);
  static const Color primaryLight = Color(0xFF312E81);
  static const Color primarySoft = Color(0xFFEEEFFE);
  static const Color accent = Color(0xFF6366F1);

  // ---- Surfaces -----------------------------------------------------------
  static const Color white = Colors.white;
  static const Color transparent = Colors.transparent;
  static const Color pageBg = Color(0xFFF4F5FA);
  static const Color border = Color(0xFFE5E7F0);
  static const Color divider = Color(0xFFECEEF5);
  static const Color shadow = Color(0x141E1B4B);


  // ---- Text ---------------------------------------------------------------
  static const Color textPrimary = Color(0xFF1B1A3A);
  static const Color textSecondary = Color(0xFF5B5F7A);
  static const Color textHint = Color(0xFF9094AD);

  // ---- Semantic -----------------------------------------------------------
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // ---- Chart / card accents (used to make the dashboard colourful) --------
  static const List<Color> chartPalette = [
    Color(0xFF6366F1),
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
    colors: [Color(0xFF1E1B4B), Color(0xFF3730A3), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient of(Color c) => LinearGradient(
    colors: [c, Color.lerp(c, Colors.white, 0.35)!],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // One accent per section so each tab has its own identity.
  static const Color dashboard = Color(0xFF6366F1); // indigo
  static const Color leads = Color(0xFF0EA5E9); // sky
  static const Color demos = Color(0xFFEC4899); // pink
  static const Color followUps = Color(0xFFF59E0B); // amber
}

/// Tokens for the phone UI (taken from the Figma mobile screens).
class MobileUi {
  MobileUi._();

  /// Royal-blue app bar / selected-tab colour.
  static const Color blue = Color(0xFF312E81);
  static const Color orange = Color(0xFFD97706);
  static const Color idleIcon = Color(0xFF94A3B8);

  // Pastel KPI tile backgrounds.
  static const Color tileLavender = Color(0xFFE9ECFB);
  static const Color tileMint = Color(0xFFE4F5EC);
  static const Color tileLilac = Color(0xFFF1ECFD);
  static const Color tilePeach = Color(0xFFFDEFE4);
  static const Color tileRose = Color(0xFFFDECEF);
  static const Color tilePale = Color(0xFFF1F3FC);
  static const Color tileCoral = Color(0xFFFDEDE6);
}
