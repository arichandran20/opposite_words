import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/practice_generator.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';

/// Interactive screen running any of Oppora's 5 practice activities
/// one question at a time with instant feedback.
class PracticeActivityScreen extends StatefulWidget {
  const PracticeActivityScreen({
    super.key,
    required this.appState,
    required this.activityType,
    this.questionCount = 5,
    this.generator,
  });

  final AppState appState;
  final PracticeActivityType activityType;
  final int questionCount;
  final PracticeGenerator? generator;

  @override
  State<PracticeActivityScreen> createState() => _PracticeActivityScreenState();
}

class _PracticeActivityScreenState extends State<PracticeActivityScreen> {
  late final List<PracticeQuestion> _questions;
  int _currentIndex = 0;
  String? _selectedOption;
  int _correctCount = 0;
  final List<String> _missedPairIds = [];

  @override
  void initState() {
    super.initState();
    final gen = widget.generator ?? PracticeGenerator();
    _questions = gen.generateQuestions(
      activityType: widget.activityType,
      pairs: widget.appState.pairs,
      count: widget.questionCount,
    );
  }

  bool get _hasAnswered => _selectedOption != null;
  bool get _isLastQuestion => _currentIndex >= _questions.length - 1;

  void _selectOption(String option) {
    if (_hasAnswered) {
      return;
    }
    final question = _questions[_currentIndex];
    setState(() {
      _selectedOption = option;
      if (option == question.correctAnswer) {
        _correctCount++;
      } else {
        _missedPairIds.add(question.pair.id);
      }
    });
  }

  Future<void> _goNext() async {
    if (!_hasAnswered) {
      return;
    }
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
      return;
    }

    final result = QuizResult(
      id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
      activityType: widget.activityType,
      totalQuestions: _questions.length,
      correctCount: _correctCount,
      completedAtIso: DateTime.now().toIso8601String(),
      missedPairIds: List<String>.from(_missedPairIds),
    );
    await widget.appState.recordQuizResult(result);

    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.quizResults,
      arguments: result,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: OpporaAppBar(title: widget.activityType.title),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding(context),
            child: const OpporaCard(
              child: Text('Add some word pairs before starting practice.'),
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final progressValue = (_currentIndex + 1) / _questions.length;
    final isCorrect = _selectedOption == question.correctAnswer;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: OpporaAppBar(
        title: widget.activityType.title,
        subtitle: 'Question ${_currentIndex + 1} of ${_questions.length}',
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: ListView(
              padding: AppSpacing.screenPadding(context),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: AppSpacing.borderRadiusXl,
                        child: LinearProgressIndicator(
                          value: progressValue,
                          minHeight: 8,
                          backgroundColor: AppColors.primaryPurpleLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryPurple,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.accentBlueLight,
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Text(
                        'Score: $_correctCount',
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.accentBlueDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  question.instruction,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OpporaCard(
                  gradient: AppColors.brandGradient,
                  borderRadius: AppSpacing.borderRadiusXl,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      Text(
                        question.promptText,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: const Color(0xF0FFFFFF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (question.highlightWord != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          question.highlightWord!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.displayWord.copyWith(
                            color: AppColors.white,
                            fontSize: 28,
                          ),
                        ),
                      ],
                      if (question.secondaryLabel != null &&
                          question.secondaryLabel!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          question.secondaryLabel!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(
                            color: const Color(0xDDFFFFFF),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ...question.options.map((option) {
                  final isSelected = option == _selectedOption;
                  final isRightOption = option == question.correctAnswer;

                  Color bgColor = Theme.of(context).colorScheme.surface;
                  Color borderColor = AppColors.borderLight;
                  Color textColor = Theme.of(context).colorScheme.onSurface;
                  IconData? trailingIcon;

                  if (_hasAnswered) {
                    if (isRightOption) {
                      bgColor = AppColors.successSoft;
                      borderColor = AppColors.success;
                      textColor = const Color(0xFF065F46);
                      trailingIcon = Icons.check_circle_rounded;
                    } else if (isSelected && !isRightOption) {
                      bgColor = AppColors.errorSoft;
                      borderColor = AppColors.error;
                      textColor = const Color(0xFF991B1B);
                      trailingIcon = Icons.cancel_rounded;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                    child: Material(
                      color: bgColor,
                      borderRadius: AppSpacing.borderRadiusMd,
                      child: InkWell(
                        borderRadius: AppSpacing.borderRadiusMd,
                        onTap: _hasAnswered ? null : () => _selectOption(option),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md + 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: AppSpacing.borderRadiusMd,
                            border: Border.all(
                              color: borderColor,
                              width: _hasAnswered &&
                                      (isRightOption || isSelected)
                                  ? 1.8
                                  : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: AppTextStyles.cardTitle.copyWith(
                                    color: textColor,
                                  ),
                                ),
                              ),
                              if (trailingIcon != null)
                                Icon(trailingIcon, color: borderColor),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (_hasAnswered) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OpporaCard(
                    backgroundColor: isCorrect
                        ? AppColors.successSoft
                        : AppColors.errorSoft,
                    showBorder: false,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.info_outline_rounded,
                              color: isCorrect
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              isCorrect ? 'Correct!' : 'Not quite right',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: isCorrect
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF991B1B),
                              ),
                            ),
                          ],
                        ),
                        if (!isCorrect) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Correct answer: ${question.correctAnswer}',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF065F46),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          question.explanation,
                          style: AppTextStyles.bodyMuted.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: AppButtonStyles.primary(),
                      onPressed: _goNext,
                      icon: Icon(
                        _isLastQuestion
                            ? Icons.emoji_events_rounded
                            : Icons.arrow_forward_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _isLastQuestion ? 'See Results' : 'Next Question',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
