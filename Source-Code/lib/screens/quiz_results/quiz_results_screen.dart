import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';
import 'package:oppora/widgets/opposite_pair_card.dart';

/// Module 8: Quiz completion and results summary screen.
class QuizResultsScreen extends StatelessWidget {
  const QuizResultsScreen({
    super.key,
    required this.appState,
    this.result,
  });

  final AppState appState;
  final QuizResult? result;

  String _headlineFor(double accuracy) {
    if (accuracy >= 80) {
      return 'Excellent Work!';
    }
    if (accuracy >= 50) {
      return 'Good Progress!';
    }
    return 'Keep Practicing!';
  }

  String _messageFor(double accuracy) {
    if (accuracy >= 80) {
      return 'You have a strong grasp of these opposite word pairs.';
    }
    if (accuracy >= 50) {
      return 'Review the missed pairs below to boost your score even higher.';
    }
    return 'Every quiz helps build memory. Save tough words and try again!';
  }

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final resolvedResult = result ??
        (routeArg is QuizResult
            ? routeArg
            : (appState.progress.quizHistory.isNotEmpty
                ? appState.progress.quizHistory.first
                : null));

    if (resolvedResult == null) {
      return Scaffold(
        appBar: const OpporaAppBar(title: 'Quiz Results'),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding(context),
            child: OpporaCard(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    size: 52,
                    color: AppColors.primaryPurple,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No quiz results yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton(
                    style: AppButtonStyles.primary(),
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(AppRoutes.quiz);
                    },
                    child: const Text('Start a Quiz'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final accuracy = resolvedResult.accuracy;
    final accuracyRounded = accuracy.round();
    final missedIdSet = resolvedResult.missedPairIds.toSet();

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final missedPairs = appState.pairs
            .where((pair) => missedIdSet.contains(pair.id))
            .toList();
        final wrongCount =
            resolvedResult.totalQuestions - resolvedResult.correctCount;

        return Scaffold(
          appBar: OpporaAppBar(
            title: 'Quiz Complete',
            subtitle: resolvedResult.activityType.title,
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: ListView(
                  padding: AppSpacing.screenPadding(context),
                  children: [
                    OpporaCard(
                      gradient: AppColors.brandGradient,
                      borderRadius: AppSpacing.borderRadiusXl,
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: Color(0x2EFFFFFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              size: 38,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            _headlineFor(accuracy),
                            style: AppTextStyles.headline.copyWith(
                              color: AppColors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _messageFor(accuracy),
                            style: AppTextStyles.bodyMuted.copyWith(
                              color: const Color(0xE6FFFFFF),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            '${resolvedResult.correctCount} / ${resolvedResult.totalQuestions}',
                            style: AppTextStyles.displayWord.copyWith(
                              color: AppColors.white,
                              fontSize: 40,
                            ),
                          ),
                          Text(
                            '$accuracyRounded% Accuracy',
                            style: AppTextStyles.cardTitle.copyWith(
                              color: const Color(0xFFE0E7FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultStatTile(
                            label: 'Correct',
                            value: '${resolvedResult.correctCount}',
                            color: AppColors.success,
                            tint: AppColors.successSoft,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _ResultStatTile(
                            label: 'Missed',
                            value: '$wrongCount',
                            color: AppColors.error,
                            tint: AppColors.errorSoft,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: AppButtonStyles.primary(),
                            onPressed: () {
                              Navigator.of(context)
                                  .pushReplacementNamed(AppRoutes.quiz);
                            },
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: const Text('Try Again'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: AppButtonStyles.outlined(),
                            onPressed: () {
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            },
                            icon: const Icon(Icons.home_outlined, size: 18),
                            label: const Text('Home'),
                          ),
                        ),
                      ],
                    ),
                    if (missedPairs.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        'Review Missed Words',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...missedPairs.map((pair) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: OppositePairCard(
                            pair: pair,
                            categoryLabel: appState.repository
                                .categoryNameById(pair.categoryId),
                            isSaved:
                                appState.progress.savedIds.contains(pair.id),
                            showMeanings: true,
                            onToggleSave: () => appState.toggleSaved(pair.id),
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.wordDetail,
                                arguments: pair,
                              );
                            },
                          ),
                        );
                      }),
                    ],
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

class _ResultStatTile extends StatelessWidget {
  const _ResultStatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.tint,
  });

  final String label;
  final String value;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return OpporaCard(
      backgroundColor: tint,
      showBorder: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.headline.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.badge.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
