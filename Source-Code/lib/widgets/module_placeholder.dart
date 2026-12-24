import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/widgets/oppora_card.dart';

/// Reusable branded placeholder used while Oppora screens are implemented.
class ModulePlaceholder extends StatelessWidget {
  const ModulePlaceholder({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: AppSpacing.screenPadding(context),
          child: OpporaCard(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: AppSpacing.borderRadiusLg,
                    boxShadow: AppSpacing.cardShadow,
                  ),
                  child: Icon(icon, size: 34, color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  description,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
