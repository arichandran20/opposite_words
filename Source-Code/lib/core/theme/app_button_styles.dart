import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';

/// Reusable button styles for consistent actions across Oppora.
abstract final class AppButtonStyles {
  static const Size _minButtonSize = Size(48, 50);

  /// Primary purple CTA button.
  static ButtonStyle primary({Color? backgroundColor}) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.primaryPurple,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.borderLight,
      disabledForegroundColor: AppColors.textMuted,
      minimumSize: _minButtonSize,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      elevation: 0,
      textStyle: AppTextStyles.button,
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMd,
      ),
    );
  }

  /// Blue filled button for secondary prominent actions (e.g., Practice).
  static ButtonStyle accentBlue() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.accentBlue,
      foregroundColor: AppColors.white,
      minimumSize: _minButtonSize,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      textStyle: AppTextStyles.button,
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMd,
      ),
    );
  }

  /// Soft lavender tonal button for subtle in-card actions.
  static ButtonStyle tonal() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.primaryPurpleLight,
      foregroundColor: AppColors.primaryPurpleDark,
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      textStyle: AppTextStyles.button.copyWith(fontSize: 14),
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMd,
      ),
    );
  }

  /// Outlined purple-bordered button for alternate actions.
  static ButtonStyle outlined() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryPurple,
      minimumSize: _minButtonSize,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      side: const BorderSide(color: AppColors.primaryPurple, width: 1.4),
      textStyle: AppTextStyles.button,
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMd,
      ),
    );
  }

  /// Compact text button for inline links and secondary navigation.
  static ButtonStyle text() {
    return TextButton.styleFrom(
      foregroundColor: AppColors.accentBlue,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      textStyle: AppTextStyles.button.copyWith(fontSize: 14),
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusSm,
      ),
    );
  }
}
