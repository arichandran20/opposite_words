import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';

/// Module 1: Home dashboard giving learners quick access to every core flow.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    super.key,
    required this.appState,
    this.onSelectTab,
  });

  final AppState appState;

  /// Switches tabs inside [AppShell] when provided (Saved = 3, Profile = 4).
  final ValueChanged<int>? onSelectTab;

  void _openSearch(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.search);
  }

  void _openWordDetail(BuildContext context, OppositePair pair) {
    Navigator.of(context).pushNamed(AppRoutes.wordDetail, arguments: pair);
  }

  void _openCategories(BuildContext context, {String? categoryId}) {
    Navigator.of(context).pushNamed(
      AppRoutes.categories,
      arguments: categoryId,
    );
  }

  void _openQuiz(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.quiz);
  }

  void _openTabOrRoute(BuildContext context, int tabIndex, String route) {
    if (onSelectTab != null) {
      onSelectTab!(tabIndex);
      return;
    }
    Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final progress = appState.progress;
        final pairs = appState.pairs;
        final dailyPair = appState.dailyWord;
        final categories = appState.categories;

        final totalQuizQuestions = progress.quizHistory.fold<int>(
          0,
          (sum, item) => sum + item.totalQuestions,
        );
        final totalQuizCorrect = progress.quizHistory.fold<int>(
          0,
          (sum, item) => sum + item.correctCount,
        );
        final accuracyPercent = totalQuizQuestions == 0
            ? 0
            : ((totalQuizCorrect / totalQuizQuestions) * 100).round();

        return Scaffold(
          appBar: OpporaAppBar(
            title: AppConstants.appName,
            subtitle: AppConstants.appTagline,
            showBrandMark: true,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'Search opposite words',
                icon: const Icon(Icons.search_rounded),
                onPressed: () => _openSearch(context),
              ),
              IconButton(
                tooltip: 'Profile & Settings',
                icon: const Icon(Icons.person_outline_rounded),
                onPressed: () => _openTabOrRoute(context, 4, AppRoutes.profile),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: ListView(
                  padding: AppSpacing.screenPadding(context),
                  children: [
                    _WelcomeHeader(learnerName: progress.learnerName),
                    const SizedBox(height: AppSpacing.lg),
                    _SearchShortcutBar(onTap: () => _openSearch(context)),
                    const SizedBox(height: AppSpacing.xl),
                    if (dailyPair != null) ...[
                      _DailyWordCard(
                        pair: dailyPair,
                        dateLabel: appState.dailyWordDate,
                        isSaved: progress.savedIds.contains(dailyPair.id),
                        onToggleSave: () => appState.toggleSaved(dailyPair.id),
                        onViewDetails: () =>
                            _openWordDetail(context, dailyPair),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                    _SectionHeader(
                      title: 'Learning Categories',
                      actionLabel: 'See all',
                      onAction: () => _openCategories(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _CategoriesGrid(
                      categories: categories,
                      pairCountFor: (id) =>
                          pairs.where((pair) => pair.categoryId == id).length,
                      onSelectCategory: (id) =>
                          _openCategories(context, categoryId: id),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _PracticeQuizCard(
                      onStartQuiz: () => _openQuiz(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SavedWordsShortcutCard(
                      savedCount: progress.savedIds.length,
                      onTap: () => _openTabOrRoute(context, 3, AppRoutes.saved),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _LearningProgressCard(
                      studiedCount: progress.studiedIds.length,
                      dailyGoal: progress.dailyGoal,
                      streakDays: progress.streakDays,
                      accuracyPercent: accuracyPercent,
                      onTap: () =>
                          _openTabOrRoute(context, 4, AppRoutes.profile),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.learnerName});

  final String learnerName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, $learnerName',
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Ready to strengthen your vocabulary with a few opposite pairs?',
          style: textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _SearchShortcutBar extends StatelessWidget {
  const _SearchShortcutBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return OpporaCard(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMd,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md + 2,
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Search opposite words...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _DailyWordCard extends StatelessWidget {
  const _DailyWordCard({
    required this.pair,
    required this.dateLabel,
    required this.isSaved,
    required this.onToggleSave,
    required this.onViewDetails,
  });

  final OppositePair pair;
  final String dateLabel;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    return OpporaCard(
      gradient: AppColors.brandGradient,
      borderRadius: AppSpacing.borderRadiusXl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      onTap: onViewDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x2EFFFFFF),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: AppColors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'DAILY WORD',
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              if (dateLabel.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  dateLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xCCFFFFFF),
                  ),
                ),
              ],
              const Spacer(),
              IconButton(
                tooltip: isSaved ? 'Remove from saved' : 'Save daily word',
                onPressed: onToggleSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                pair.word,
                style: AppTextStyles.displayWord.copyWith(
                  color: AppColors.white,
                  fontSize: 28,
                ),
              ),
              const Icon(
                Icons.compare_arrows_rounded,
                color: Color(0xDDFFFFFF),
                size: 26,
              ),
              Text(
                pair.opposite,
                style: AppTextStyles.displayWord.copyWith(
                  color: const Color(0xFFE0E7FF),
                  fontSize: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${pair.partOfSpeech}  •  ${pair.difficulty.label}',
            style: AppTextStyles.caption.copyWith(
              color: const Color(0xDDFFFFFF),
            ),
          ),
          if (pair.wordMeaning.isNotEmpty ||
              pair.oppositeMeaning.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: const Color(0x1FFFFFFF),
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pair.wordMeaning.isNotEmpty)
                    Text(
                      '${pair.word}: ${pair.wordMeaning}',
                      style: AppTextStyles.bodyMuted.copyWith(
                        color: const Color(0xF5FFFFFF),
                        fontSize: 13,
                      ),
                    ),
                  if (pair.wordMeaning.isNotEmpty &&
                      pair.oppositeMeaning.isNotEmpty)
                    const SizedBox(height: AppSpacing.xs),
                  if (pair.oppositeMeaning.isNotEmpty)
                    Text(
                      '${pair.opposite}: ${pair.oppositeMeaning}',
                      style: AppTextStyles.bodyMuted.copyWith(
                        color: const Color(0xE6E0E7FF),
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (pair.exampleWord.isNotEmpty)
            Text(
              '"${pair.exampleWord}"',
              style: AppTextStyles.body.copyWith(
                color: const Color(0xF0FFFFFF),
                fontStyle: FontStyle.italic,
                fontSize: 14,
              ),
            ),
          if (pair.exampleOpposite.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '"${pair.exampleOpposite}"',
              style: AppTextStyles.body.copyWith(
                color: const Color(0xDDE0E7FF),
                fontStyle: FontStyle.italic,
                fontSize: 14,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.primaryPurpleDark,
                  minimumSize: const Size(0, 44),
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                  textStyle: AppTextStyles.button.copyWith(fontSize: 14),
                ),
                onPressed: onViewDetails,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Study Pair'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white,
                  side: const BorderSide(color: Color(0x99FFFFFF)),
                  minimumSize: const Size(0, 44),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                  textStyle: AppTextStyles.button.copyWith(fontSize: 14),
                ),
                onPressed: onToggleSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 18,
                ),
                label: Text(isSaved ? 'Saved' : 'Save Word'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        TextButton(
          style: AppButtonStyles.text(),
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({
    required this.categories,
    required this.pairCountFor,
    required this.onSelectCategory,
  });

  final List<LearningCategory> categories;
  final int Function(String categoryId) pairCountFor;
  final ValueChanged<String> onSelectCategory;

  IconData _iconForKey(String key) {
    return switch (key) {
      'mood' => Icons.mood_outlined,
      'straighten' => Icons.straighten_rounded,
      'eco' => Icons.eco_outlined,
      'speed' => Icons.speed_rounded,
      'bolt' => Icons.bolt_outlined,
      'star' => Icons.star_outline_rounded,
      'schedule' => Icons.schedule_rounded,
      'place' => Icons.place_outlined,
      'home' => Icons.home_outlined,
      'school' => Icons.school_outlined,
      'tune' => Icons.tune_outlined,
      _ => Icons.category_outlined,
    };
  }

  Color _tintForIndex(int index) {
    return index.isEven
        ? AppColors.primaryPurpleLight
        : AppColors.accentBlueLight;
  }

  Color _iconColorForIndex(int index) {
    return index.isEven ? AppColors.primaryPurple : AppColors.accentBlue;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        const spacing = AppSpacing.md;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(categories.length, (index) {
            final category = categories[index];
            final count = pairCountFor(category.id);

            return SizedBox(
              width: itemWidth,
              child: OpporaCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                onTap: () => onSelectCategory(category.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _tintForIndex(index),
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Icon(
                        _iconForKey(category.iconKey),
                        color: _iconColorForIndex(index),
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      count == 1 ? '1 pair' : '$count pairs',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _PracticeQuizCard extends StatelessWidget {
  const _PracticeQuizCard({required this.onStartQuiz});

  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return OpporaCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: onStartQuiz,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.accentBlueLight,
              borderRadius: AppSpacing.borderRadiusMd,
            ),
            child: const Icon(
              Icons.quiz_rounded,
              color: AppColors.accentBlue,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Practice Quiz', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Check your recall with quick multiple-choice questions.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton(
                  style: AppButtonStyles.accentBlue().copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size(0, 38)),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    ),
                  ),
                  onPressed: onStartQuiz,
                  child: const Text('Start Quiz'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedWordsShortcutCard extends StatelessWidget {
  const _SavedWordsShortcutCard({
    required this.savedCount,
    required this.onTap,
  });

  final int savedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = savedCount == 1 ? '1 saved pair' : '$savedCount saved pairs';

    return OpporaCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primaryPurpleLight,
              borderRadius: AppSpacing.borderRadiusMd,
            ),
            child: const Icon(
              Icons.bookmark_rounded,
              color: AppColors.primaryPurple,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saved Words', style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '$label ready to revisit',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.primaryPurple,
          ),
        ],
      ),
    );
  }
}

class _LearningProgressCard extends StatelessWidget {
  const _LearningProgressCard({
    required this.studiedCount,
    required this.dailyGoal,
    required this.streakDays,
    required this.accuracyPercent,
    required this.onTap,
  });

  final int studiedCount;
  final int dailyGoal;
  final int streakDays;
  final int accuracyPercent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safeGoal = dailyGoal <= 0 ? 1 : dailyGoal;
    final ratio = (studiedCount / safeGoal).clamp(0.0, 1.0);

    return OpporaCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Learning Progress', style: textTheme.titleMedium),
              Text(
                '$studiedCount / $dailyGoal goal',
                style: AppTextStyles.badge.copyWith(
                  color: AppColors.primaryPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: AppSpacing.borderRadiusXl,
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.primaryPurpleLight,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _ProgressStat(
                  label: 'Studied',
                  value: '$studiedCount',
                  color: AppColors.primaryPurple,
                ),
              ),
              Expanded(
                child: _ProgressStat(
                  label: 'Streak',
                  value: '${streakDays}d',
                  color: AppColors.accentBlue,
                ),
              ),
              Expanded(
                child: _ProgressStat(
                  label: 'Accuracy',
                  value: '$accuracyPercent%',
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.sectionTitle.copyWith(color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: textTheme.bodySmall),
      ],
    );
  }
}
