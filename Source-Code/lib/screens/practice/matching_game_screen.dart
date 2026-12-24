import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/matching_game_service.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';

/// Interactive touch-friendly Match the Opposite board game.
class MatchingGameScreen extends StatefulWidget {
  const MatchingGameScreen({
    super.key,
    required this.appState,
    this.pairCount = 6,
    this.random,
  });

  final AppState appState;
  final int pairCount;
  final Random? random;

  @override
  State<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends State<MatchingGameScreen> {
  late final MatchingGameSession _session;
  Timer? _clockTimer;
  Timer? _mismatchTimer;
  int _elapsedSeconds = 0;
  bool _recordedResult = false;
  MatchAttemptResult _lastResult = MatchAttemptResult.waiting;

  @override
  void initState() {
    super.initState();
    _session = MatchingGameSession(
      sourcePairs: widget.appState.pairs,
      pairCount: widget.pairCount,
      random: widget.random,
    );
    _startTimer();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _mismatchTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _session.isComplete) {
        return;
      }
      setState(() => _elapsedSeconds++);
    });
  }

  void _handleResult(MatchAttemptResult result) {
    _mismatchTimer?.cancel();
    _lastResult = result;

    if (result == MatchAttemptResult.mismatched) {
      _mismatchTimer = Timer(const Duration(milliseconds: 800), () {
        if (!mounted) {
          return;
        }
        setState(() {
          _session.clearMismatch();
          _lastResult = MatchAttemptResult.waiting;
        });
      });
    }

    if (_session.isComplete && !_recordedResult) {
      _recordedResult = true;
      _clockTimer?.cancel();
      final correctCount = max(0, _session.totalPairs - _session.mistakes);
      widget.appState.recordQuizResult(
        QuizResult(
          id: 'match_${DateTime.now().millisecondsSinceEpoch}',
          activityType: PracticeActivityType.matchOpposite,
          totalQuestions: _session.totalPairs,
          correctCount: correctCount,
          completedAtIso: DateTime.now().toIso8601String(),
          missedPairIds: const [],
        ),
      );
    }
  }

  void _onTapWord(String pairId) {
    setState(() {
      final result = _session.selectWord(pairId);
      _handleResult(result);
    });
  }

  void _onTapOpposite(String pairId) {
    setState(() {
      final result = _session.selectOpposite(pairId);
      _handleResult(result);
    });
  }

  void _replay() {
    _mismatchTimer?.cancel();
    setState(() {
      _session.reset();
      _elapsedSeconds = 0;
      _recordedResult = false;
      _lastResult = MatchAttemptResult.waiting;
    });
    _startTimer();
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    if (_session.totalPairs == 0) {
      return Scaffold(
        appBar: const OpporaAppBar(title: 'Match the Opposite'),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding(context),
            child: const OpporaCard(
              child: Text('No word pairs available for matching yet.'),
            ),
          ),
        ),
      );
    }

    final score = _session.calculateScore(elapsedSeconds: _elapsedSeconds);
    final progress = _session.completedCount / _session.totalPairs;

    return Scaffold(
      appBar: OpporaAppBar(
        title: 'Match the Opposite',
        subtitle: '${_session.completedCount} / ${_session.totalPairs} matched',
        actions: [
          IconButton(
            tooltip: 'Replay game',
            onPressed: _replay,
            icon: const Icon(Icons.replay_rounded),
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
                _StatsBar(
                  completedText:
                      '${_session.completedCount}/${_session.totalPairs}',
                  timerText: _formatTime(_elapsedSeconds),
                  scoreText: '$score',
                ),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: AppSpacing.borderRadiusXl,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppColors.primaryPurpleLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primaryPurple,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _FeedbackBanner(
                  isComplete: _session.isComplete,
                  lastResult: _lastResult,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_session.isComplete)
                  _CompletionCard(
                    score: score,
                    timeText: _formatTime(_elapsedSeconds),
                    pairsCount: _session.totalPairs,
                    mistakes: _session.mistakes,
                    onReplay: _replay,
                    onDone: () => Navigator.of(context).pop(),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'WORDS',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.badge.copyWith(
                            color: AppColors.primaryPurple,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'OPPOSITES',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.badge.copyWith(
                            color: AppColors.accentBlue,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: _session.wordCards.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm + 2,
                              ),
                              child: _MatchTile(
                                label: item.label,
                                isMatched: _session.matchedPairIds
                                    .contains(item.pairId),
                                isSelected:
                                    _session.selectedWordPairId == item.pairId,
                                isMismatched: _session.mismatchedWordPairId ==
                                    item.pairId,
                                accentColor: AppColors.primaryPurple,
                                selectedTint: AppColors.primaryPurpleLight,
                                onTap: () => _onTapWord(item.pairId),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          children: _session.oppositeCards.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm + 2,
                              ),
                              child: _MatchTile(
                                label: item.label,
                                isMatched: _session.matchedPairIds
                                    .contains(item.pairId),
                                isSelected: _session.selectedOppositePairId ==
                                    item.pairId,
                                isMismatched:
                                    _session.mismatchedOppositePairId ==
                                        item.pairId,
                                accentColor: AppColors.accentBlue,
                                selectedTint: AppColors.accentBlueLight,
                                onTap: () => _onTapOpposite(item.pairId),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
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

class _StatsBar extends StatelessWidget {
  const _StatsBar({
    required this.completedText,
    required this.timerText,
    required this.scoreText,
  });

  final String completedText;
  final String timerText;
  final String scoreText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatChip(
            icon: Icons.check_circle_outline_rounded,
            label: 'Matched',
            value: completedText,
            color: AppColors.primaryPurple,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.timer_outlined,
            label: 'Time',
            value: timerText,
            color: AppColors.accentBlue,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.star_outline_rounded,
            label: 'Score',
            value: scoreText,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return OpporaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.cardTitle.copyWith(color: color),
          ),
          Text(
            label,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.isComplete,
    required this.lastResult,
  });

  final bool isComplete;
  final MatchAttemptResult lastResult;

  @override
  Widget build(BuildContext context) {
    if (isComplete) {
      return const SizedBox.shrink();
    }

    final (text, bg, fg, icon) = switch (lastResult) {
      MatchAttemptResult.matched => (
          'Great match! Keep going.',
          AppColors.successSoft,
          const Color(0xFF065F46),
          Icons.check_circle_rounded,
        ),
      MatchAttemptResult.mismatched => (
          'Not a match. Try another pair!',
          AppColors.errorSoft,
          const Color(0xFF991B1B),
          Icons.error_outline_rounded,
        ),
      MatchAttemptResult.waiting => (
          'Tap one word on the left and its opposite on the right.',
          AppColors.surfaceTint,
          AppColors.textSecondary,
          Icons.touch_app_outlined,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMuted.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.label,
    required this.isMatched,
    required this.isSelected,
    required this.isMismatched,
    required this.accentColor,
    required this.selectedTint,
    required this.onTap,
  });

  final String label;
  final bool isMatched;
  final bool isSelected;
  final bool isMismatched;
  final Color accentColor;
  final Color selectedTint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = Theme.of(context).colorScheme.surface;
    Color border = AppColors.borderLight;
    Color fg = Theme.of(context).colorScheme.onSurface;
    IconData? icon;

    if (isMatched) {
      bg = AppColors.successSoft;
      border = AppColors.success;
      fg = const Color(0xFF065F46);
      icon = Icons.check_circle_rounded;
    } else if (isMismatched) {
      bg = AppColors.errorSoft;
      border = AppColors.error;
      fg = const Color(0xFF991B1B);
      icon = Icons.cancel_rounded;
    } else if (isSelected) {
      bg = selectedTint;
      border = accentColor;
      fg = accentColor;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: border,
          width: (isSelected || isMatched || isMismatched) ? 2.0 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppSpacing.borderRadiusMd,
        child: InkWell(
          borderRadius: AppSpacing.borderRadiusMd,
          onTap: isMatched ? null : onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(color: fg),
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 4),
                  Icon(icon, size: 18, color: border),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({
    required this.score,
    required this.timeText,
    required this.pairsCount,
    required this.mistakes,
    required this.onReplay,
    required this.onDone,
  });

  final int score;
  final String timeText;
  final int pairsCount;
  final int mistakes;
  final VoidCallback onReplay;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return OpporaCard(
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
              color: AppColors.white,
              size: 38,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'All Pairs Matched!',
            style: AppTextStyles.headline.copyWith(color: AppColors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            mistakes == 0
                ? 'Perfect round! Zero mistakes.'
                : 'Completed $pairsCount pairs in $timeText with $mistakes mistake${mistakes == 1 ? '' : 's'}.',
            style: AppTextStyles.bodyMuted.copyWith(
              color: const Color(0xE6FFFFFF),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '$score pts',
            style: AppTextStyles.displayWord.copyWith(
              color: AppColors.white,
              fontSize: 36,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primaryPurpleDark,
                    minimumSize: const Size(0, 48),
                    elevation: 0,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppSpacing.borderRadiusMd,
                    ),
                  ),
                  onPressed: onReplay,
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: const Text('Play Again'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white,
                    side: const BorderSide(color: Color(0xB3FFFFFF)),
                    minimumSize: const Size(0, 48),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppSpacing.borderRadiusMd,
                    ),
                  ),
                  onPressed: onDone,
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
