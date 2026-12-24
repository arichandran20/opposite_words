import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';

/// Reusable typography styles for Oppora designed for readability on mobile.
abstract final class AppTextStyles {
  static const TextStyle brandName = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle tagline = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.3,
    color: AppColors.textMuted,
  );

  static const TextStyle displayWord = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.2,
  );

  static const TextStyle badge = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.2,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textMuted,
  );

  /// Builds a coherent Material 3 [TextTheme] adapted for light or dark brightness.
  static TextTheme buildTextTheme({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? AppColors.white : AppColors.textPrimary;
    final secondary = isDark ? const Color(0xFFCBD5E1) : AppColors.textSecondary;
    final muted = isDark ? const Color(0xFF94A3B8) : AppColors.textMuted;

    return TextTheme(
      displaySmall: displayWord.copyWith(color: primary),
      headlineMedium: headline.copyWith(color: primary),
      headlineSmall: sectionTitle.copyWith(fontSize: 21, color: primary),
      titleLarge: sectionTitle.copyWith(color: primary),
      titleMedium: cardTitle.copyWith(color: primary),
      titleSmall: cardTitle.copyWith(fontSize: 14, color: primary),
      bodyLarge: body.copyWith(color: primary),
      bodyMedium: bodyMuted.copyWith(color: secondary),
      bodySmall: caption.copyWith(color: muted),
      labelLarge: button,
      labelMedium: badge.copyWith(color: primary),
      labelSmall: caption.copyWith(fontSize: 11, color: muted),
    );
  }
}
