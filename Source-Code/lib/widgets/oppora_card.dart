import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';

/// Consistent rounded card with subtle shadow used across Oppora.
class OpporaCard extends StatelessWidget {
  const OpporaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.gradient,
    this.borderRadius = AppSpacing.borderRadiusLg,
    this.showBorder = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Gradient? gradient;
  final BorderRadius borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasGradient = gradient != null;

    final decoration = BoxDecoration(
      color: hasGradient
          ? null
          : (backgroundColor ??
              (isDark ? AppColors.surfaceDark : AppColors.white)),
      gradient: gradient,
      borderRadius: borderRadius,
      border: (!hasGradient && showBorder)
          ? Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            )
          : null,
      boxShadow: hasGradient
          ? AppSpacing.heroShadow
          : (isDark ? const [] : AppSpacing.cardShadow),
    );

    final content = Padding(padding: padding, child: child);

    return Container(
      margin: margin,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: onTap == null
            ? content
            : InkWell(
                borderRadius: borderRadius,
                onTap: onTap,
                child: content,
              ),
      ),
    );
  }
}
