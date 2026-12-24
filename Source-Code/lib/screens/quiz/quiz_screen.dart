import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_constants.dart';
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

/// Module 7: Complete 10-question multiple-choice opposite-words quiz.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.appState,
    this.questionCount = AppConstants.defaultQuizLength,
    this.generator,
  });

  final AppState appState;
  final int questionCount;
  final PracticeGenerator? generator;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const List<String> _optionLabels = ['A', 'B', 'C', 'D'];

  late final List<PracticeQuestion> _questions;
  int _currentIndex = 0;
  String? _selectedOption;
  int _correctCount = 0;
  final List<String> _missedPairIds = [];
  bool _isFinishing = false;

  @override
  void initState() {
    super.initState();
    final gen = widget.generator ?? PracticeGenerator();
    _questions = gen.generateQuestions(
      activityType: PracticeActivityType.multipleChoice,
      pairs: widget.appState.pairs,
      count: widget.questionCount,
    );
  }

  bool get _hasSubmitted => _selectedOption != null;
  bool get _isLastQuestion => _currentIndex >= _questions.length - 1;

  void _selectOption(String option) {
    // Prevent multiple submissions for a single question.
    if (_hasSubmitted) {
      return;
    }
    final question = _questions[_currentIndex];
    final isCorrect = option == question.pair.opposite;
    setState(() {
      _selectedOption = option;
      if (isCorrect) {
        _correctCount++;
      } else {
        _missedPairIds.add(question.pair.id);
      }
    });
  }

  Future<void> _onNextPressed() async {
    if (!_hasSubmitted || _isFinishing) {
      return;
    }
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
      return;
    }

    _isFinishing = true;
    final result = QuizResult(
      id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
      activityType: PracticeActivityType.multipleChoice,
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
        appBar: const OpporaAppBar(title: 'Opposite Words Quiz'),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding(context),
            child: const OpporaCard(
              child: Text('No word pairs are loaded for a quiz yet.'),
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final correctAntonym = question.pair.opposite;
    final isCorrect = _selectedOption == correctAntonym;
    final progress = (_currentIndex + 1) / _questions.length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: OpporaAppBar(
        title: 'Opposite Words Quiz',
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
                          value: progress,
                          minHeight: 9,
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
                        'Score: $_correctCount/${_questions.length}',
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.accentBlueDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                OpporaCard(
                  gradient: AppColors.brandGradient,
                  borderRadius: AppSpacing.borderRadiusXl,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      Text(
                        'CHOOSE THE OPPOSITE OF',
                        style: AppTextStyles.badge.copyWith(
                          color: const Color(0xCCFFFFFF),
                          fontSize: 11,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        question.pair.word,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.displayWord.copyWith(
                          color: AppColors.white,
                          fontSize: 32,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${question.pair.partOfSpeech}  •  ${question.pair.difficulty.label}',
                        style: AppTextStyles.caption.copyWith(
                          color: const Color(0xDDFFFFFF),
                        ),
                      ),
                      if (question.pair.wordMeaning.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          question.pair.wordMeaning,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMuted.copyWith(
                            color: const Color(0xF0FFFFFF),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Select one answer:',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...List.generate(question.options.length, (index) {
                  final option = question.options[index];
                  final label = index < _optionLabels.length
                      ? _optionLabels[index]
                      : '${index + 1}';
                  final isSelected = option == _selectedOption;
                  final isRightOption = option == correctAntonym;

                  Color bgColor = Theme.of(context).colorScheme.surface;
                  Color borderColor = AppColors.borderLight;
                  Color badgeBg = AppColors.primaryPurpleLight;
                  Color badgeFg = AppColors.primaryPurpleDark;
                  Color textColor = Theme.of(context).colorScheme.onSurface;
                  IconData? statusIcon;

                  if (_hasSubmitted) {
                    if (isRightOption) {
                      bgColor = AppColors.successSoft;
                      borderColor = AppColors.success;
                      badgeBg = AppColors.success;
                      badgeFg = AppColors.white;
                      textColor = const Color(0xFF065F46);
                      statusIcon = Icons.check_circle_rounded;
                    } else if (isSelected && !isRightOption) {
                      bgColor = AppColors.errorSoft;
                      borderColor = AppColors.error;
                      badgeBg = AppColors.error;
                      badgeFg = AppColors.white;
                      textColor = const Color(0xFF991B1B);
                      statusIcon = Icons.cancel_rounded;
                    }
                  } else if (isSelected) {
                    bgColor = AppColors.primaryPurpleLight;
                    borderColor = AppColors.primaryPurple;
                    badgeBg = AppColors.primaryPurple;
                    badgeFg = AppColors.white;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                    child: Material(
                      color: bgColor,
                      borderRadius: AppSpacing.borderRadiusMd,
                      child: InkWell(
                        borderRadius: AppSpacing.borderRadiusMd,
                        onTap: _hasSubmitted ? null : () => _selectOption(option),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: AppSpacing.borderRadiusMd,
                            border: Border.all(
                              color: borderColor,
                              width: _hasSubmitted &&
                                      (isSelected || isRightOption)
                                  ? 2.0
                                  : 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius: AppSpacing.borderRadiusSm,
                                ),
                                child: Text(
                                  label,
                                  style: AppTextStyles.badge.copyWith(
                                    color: badgeFg,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  option,
                                  style: AppTextStyles.cardTitle.copyWith(
                                    color: textColor,
                                  ),
                                ),
                              ),
                              if (statusIcon != null)
                                Icon(statusIcon, color: borderColor),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (_hasSubmitted) ...[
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
                                  : Icons.error_outline_rounded,
                              color: isCorrect
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              isCorrect ? 'Correct!' : 'Incorrect',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: isCorrect
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF991B1B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          isCorrect
                              ? '"${question.pair.word}" ↔ "$correctAntonym" is right.'
                              : 'Correct answer: $correctAntonym (${question.pair.word} ↔ $correctAntonym).',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (question.pair.exampleOpposite.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '"${question.pair.exampleOpposite}"',
                            style: AppTextStyles.bodyMuted.copyWith(
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: AppButtonStyles.primary(),
                      onPressed: _onNextPressed,
                      icon: Icon(
                        _isLastQuestion
                            ? Icons.emoji_events_rounded
                            : Icons.arrow_forward_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _isLastQuestion ? 'Finish Quiz' : 'Next Question',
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
