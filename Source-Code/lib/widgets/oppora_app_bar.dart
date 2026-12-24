import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';

/// Shared branded app bar used across Oppora screens.
class OpporaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const OpporaAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBrandMark = false,
    this.automaticallyImplyLeading = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBrandMark;
  final bool automaticallyImplyLeading;

  double get _toolbarHeight => subtitle == null ? 60 : 68;

  @override
  Size get preferredSize => Size.fromHeight(_toolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.white : AppColors.textPrimary;
    final subtitleColor =
        isDark ? const Color(0xFF94A3B8) : AppColors.textMuted;

    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      toolbarHeight: _toolbarHeight,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      title: Row(
        children: [
          if (showBrandMark) ...[
            const OpporaBrandMark(size: 36),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.brandName.copyWith(color: titleColor),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tagline.copyWith(color: subtitleColor),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: actions,
    );
  }
}

/// Compact purple-blue emblem representing opposite word pairs.
class OpporaBrandMark extends StatelessWidget {
  const OpporaBrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: AppSpacing.cardShadow,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.compare_arrows_rounded,
        color: AppColors.white,
        size: size * 0.58,
      ),
    );
  }
}
