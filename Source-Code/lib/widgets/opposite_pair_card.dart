import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/widgets/oppora_card.dart';

/// Reusable card displaying a word, its opposite, metadata badges, and save action.
class OppositePairCard extends StatelessWidget {
  const OppositePairCard({
    super.key,
    required this.pair,
    required this.categoryLabel,
    required this.isSaved,
    required this.onToggleSave,
    required this.onTap,
    this.showMeanings = false,
  });

  final OppositePair pair;
  final String categoryLabel;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  /// When true, displays both word and opposite meanings inside the card.
  final bool showMeanings;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return OpporaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      pair.word,
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    Icon(
                      Icons.compare_arrows_rounded,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    Text(
                      pair.opposite,
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isSaved
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                visualDensity: VisualDensity.compact,
                onPressed: onToggleSave,
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved
                      ? AppColors.primaryPurple
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _MetadataBadge(
                label: categoryLabel,
                backgroundColor: AppColors.primaryPurpleLight,
                textColor: AppColors.primaryPurpleDark,
              ),
              _MetadataBadge(
                label: pair.partOfSpeech,
                backgroundColor: AppColors.accentBlueLight,
                textColor: AppColors.accentBlueDark,
              ),
              _MetadataBadge(
                label: pair.difficulty.label,
                backgroundColor: AppColors.surfaceTint,
                textColor: AppColors.textSecondary,
              ),
            ],
          ),
          if (showMeanings &&
              (pair.wordMeaning.isNotEmpty ||
                  pair.oppositeMeaning.isNotEmpty)) ...[
            const SizedBox(height: AppSpacing.sm),
            if (pair.wordMeaning.isNotEmpty)
              Text(
                '${pair.word}: ${pair.wordMeaning}',
                style: textTheme.bodySmall?.copyWith(fontSize: 13),
              ),
            if (pair.wordMeaning.isNotEmpty &&
                pair.oppositeMeaning.isNotEmpty)
              const SizedBox(height: 3),
            if (pair.oppositeMeaning.isNotEmpty)
              Text(
                '${pair.opposite}: ${pair.oppositeMeaning}',
                style: textTheme.bodySmall?.copyWith(fontSize: 13),
              ),
          ] else if (pair.exampleWord.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              pair.exampleWord,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetadataBadge extends StatelessWidget {
  const _MetadataBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Text(
        label,
        style: AppTextStyles.badge.copyWith(
          fontSize: 11,
          color: textColor,
        ),
      ),
    );
  }
}
