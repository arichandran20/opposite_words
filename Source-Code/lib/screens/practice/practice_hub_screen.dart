import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/screens/practice/matching_game_screen.dart';
import 'package:oppora/screens/practice/practice_activity_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';

/// Module 6: Practice hub showcasing all five interactive learning activities.
class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({super.key, required this.appState});

  final AppState appState;

  static IconData _iconFor(PracticeActivityType type) {
    return switch (type) {
      PracticeActivityType.matchOpposite => Icons.compare_arrows_rounded,
      PracticeActivityType.fillInBlank => Icons.edit_note_rounded,
      PracticeActivityType.multipleChoice => Icons.checklist_rounded,
      PracticeActivityType.identifyOpposite => Icons.search_rounded,
      PracticeActivityType.trueOrFalse => Icons.rule_rounded,
    };
  }

  void _startActivity(BuildContext context, PracticeActivityType type) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => type == PracticeActivityType.matchOpposite
            ? MatchingGameScreen(appState: appState)
            : PracticeActivityScreen(
                appState: appState,
                activityType: type,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final history = appState.progress.quizHistory;
        final completedCount = history.length;
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: const OpporaAppBar(
            title: 'Practice',
            subtitle: '5 interactive activities',
            automaticallyImplyLeading: false,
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
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: const BoxDecoration(
                              color: Color(0x2EFFFFFF),
                              borderRadius: AppSpacing.borderRadiusMd,
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: AppColors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Practice Makes Confident',
                                  style: AppTextStyles.sectionTitle.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  completedCount == 0
                                      ? 'Pick any activity below to start learning!'
                                      : '$completedCount practice session${completedCount == 1 ? '' : 's'} completed.',
                                  style: AppTextStyles.bodyMuted.copyWith(
                                    color: const Color(0xE6FFFFFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text('Choose an Activity', style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.md),
                    ...List.generate(PracticeActivityType.values.length,
                        (index) {
                      final type = PracticeActivityType.values[index];
                      final isPurple = index.isEven;
                      final tint = isPurple
                          ? AppColors.primaryPurpleLight
                          : AppColors.accentBlueLight;
                      final accent = isPurple
                          ? AppColors.primaryPurple
                          : AppColors.accentBlue;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: OpporaCard(
                          onTap: () => _startActivity(context, type),
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: tint,
                                  borderRadius: AppSpacing.borderRadiusMd,
                                ),
                                child: Icon(
                                  _iconFor(type),
                                  color: accent,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      type.title,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      type.subtitle,
                                      style: textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tint,
                                        borderRadius:
                                            AppSpacing.borderRadiusSm,
                                      ),
                                      child: Text(
                                        '5 questions',
                                        style: AppTextStyles.badge.copyWith(
                                          fontSize: 11,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: accent,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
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
