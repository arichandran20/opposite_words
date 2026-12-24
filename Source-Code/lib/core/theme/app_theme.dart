import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';

/// Material 3 theme configuration for Oppora using a purple, blue, and white palette.
abstract final class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryPurple,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primaryPurple,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.primaryPurpleLight,
      onPrimaryContainer: AppColors.primaryPurpleDark,
      secondary: AppColors.accentBlue,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.accentBlueLight,
      onSecondaryContainer: AppColors.accentBlueDark,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderLight,
      error: AppColors.error,
      onError: AppColors.white,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.backgroundLight,
      appBarBackground: AppColors.white,
      dividerColor: AppColors.borderLight,
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryPurple,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFA78BFA),
      onPrimary: AppColors.textPrimary,
      primaryContainer: const Color(0xFF3B1F7A),
      onPrimaryContainer: AppColors.primaryPurpleLight,
      secondary: const Color(0xFF60A5FA),
      onSecondary: const Color(0xFF0F172A),
      secondaryContainer: const Color(0xFF1E3A8A),
      onSecondaryContainer: AppColors.accentBlueLight,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.white,
      onSurfaceVariant: const Color(0xFFCBD5E1),
      outline: AppColors.borderDark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.backgroundDark,
      appBarBackground: AppColors.surfaceDark,
      dividerColor: AppColors.borderDark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color appBarBackground,
    required Color dividerColor,
  }) {
    final textTheme = AppTextStyles.buildTextTheme(
      brightness: colorScheme.brightness,
    );
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: appBarBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: isDark ? null : AppButtonStyles.primary(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: isDark ? null : AppButtonStyles.accentBlue(),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: isDark ? null : AppButtonStyles.outlined(),
      ),
      textButtonTheme: TextButtonThemeData(
        style: isDark ? null : AppButtonStyles.text(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: appBarBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTextStyles.caption.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusSm,
        ),
        side: BorderSide(color: dividerColor),
        selectedColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
