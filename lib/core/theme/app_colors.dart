import "package:flutter/material.dart";

/// CreateHER brand — purple gradient shell + pink interactive accent.
abstract final class AppColors {
  /// Dark purple gradient endpoints (chat / primary shell).
  static const Color gradientTop = Color(0xFF1A0D2E);
  static const Color gradientBottom = Color(0xFF2D1B4E);

  /// Primary interactive accent (buttons, bubbles, focus).
  static const Color accentPink = Color(0xFFFF6B9D);

  /// Glass surfaces (light frost on dark).
  static const Color glassFill = Color(0x33FFFFFF);
  static const Color glassBorder = Color(0x4DFF6B9D);
  static const Color glassHighlight = Color(0x1AFFFFFF);

  /// Text on gradient.
  static const Color textPrimary = Color(0xFFF8F5FF);
  static const Color textSecondary = Color(0xFFB8A8D9);

  /// Human / online indicators.
  static const Color humanPulse = Color(0xFFFF6B9D);
  static const Color onlineGreen = Color(0xFF5CE1A3);

  /// Legacy palette (avatar flow screens).
  static const Color rose = Color(0xFFE8B4BC);
  static const Color roseDeep = Color(0xFFC77B8B);
  static const Color plum = Color(0xFF2D1B2E);
  static const Color plumSurface = Color(0xFF3D2A3F);
  static const Color champagne = Color(0xFFF3E5D8);
  static const Color gold = Color(0xFFD4AF7A);
  static const Color ink = Color(0xFF1A1216);
  static const Color mist = Color(0xFFF8F4F6);
}
