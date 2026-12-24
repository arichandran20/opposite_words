import 'package:flutter/material.dart';

/// Oppora brand color palette built around purple, blue, and white.
abstract final class AppColors {
  // Primary brand — Royal Purple
  static const Color primaryPurple = Color(0xFF6D28D9);
  static const Color primaryPurpleDark = Color(0xFF5B21B6);
  static const Color primaryPurpleLight = Color(0xFFEDE9FE);

  // Secondary brand — Clear Educational Blue
  static const Color accentBlue = Color(0xFF2563EB);
  static const Color accentBlueDark = Color(0xFF1D4ED8);
  static const Color accentBlueLight = Color(0xFFDBEAFE);

  // Light mode neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF8F7FC);
  static const Color surfaceTint = Color(0xFFF1EFFA);
  static const Color borderLight = Color(0xFFE4E0F3);

  // Typography colors
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  // Semantic feedback colors
  static const Color success = Color(0xFF059669);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEE2E2);

  // Subtle shadow tints (explicit alpha avoids version-specific helpers)
  static const Color shadowPurple = Color(0x144C1D95);
  static const Color shadowBlue = Color(0x121D4ED8);

  // Dark mode surfaces
  static const Color backgroundDark = Color(0xFF0F1020);
  static const Color surfaceDark = Color(0xFF191B30);
  static const Color borderDark = Color(0xFF2B2E4A);

  /// Signature purple-to-blue gradient for hero cards and brand marks.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, accentBlue],
  );
}
