import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/screens/practice/matching_game_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/matching_game_service.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

class _MatchFakeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async => const [];

  @override
  Future<List<OppositePair>> loadPairs() async => const [
        OppositePair(
          id: 'p1',
          word: 'Happy',
          opposite: 'Sad',
          categoryId: 'emotions',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.beginner,
          exampleWord: 'Happy day.',
          exampleOpposite: 'Sad song.',
          usageTip: 'Mood.',
        ),
        OppositePair(
          id: 'p2',
          word: 'Hot',
          opposite: 'Cold',
          categoryId: 'nature',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.beginner,
          exampleWord: 'Hot tea.',
          exampleOpposite: 'Cold ice.',
          usageTip: 'Temp.',
        ),
        OppositePair(
          id: 'p3',
          word: 'Big',
          opposite: 'Small',
          categoryId: 'size',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.beginner,
          exampleWord: 'Big box.',
          exampleOpposite: 'Small cup.',
          usageTip: 'Size.',
        ),
      ];
}

void main() {
  test('MatchingGameSession validates matches, mistakes, scoring, and reset',
      () async {
    final pairs = await _MatchFakeDataSource().loadPairs();
    final session = MatchingGameSession(
      sourcePairs: pairs,
      pairCount: 3,
      random: Random(5),
    );

    expect(session.wordCards.length, 3);
    expect(session.oppositeCards.length, 3);
    expect(session.isComplete, isFalse);

    // Wrong match increments mistakes and records mismatch IDs.
    expect(session.selectWord('p1'), MatchAttemptResult.waiting);
    expect(session.selectOpposite('p2'), MatchAttemptResult.mismatched);
    expect(session.mistakes, 1);
    expect(session.mismatchedWordPairId, 'p1');
    expect(session.mismatchedOppositePairId, 'p2');

    // Correct matches complete the board.
    expect(session.selectWord('p1'), MatchAttemptResult.waiting);
    expect(session.selectOpposite('p1'), MatchAttemptResult.matched);
    expect(session.selectWord('p2'), MatchAttemptResult.waiting);
    expect(session.selectOpposite('p2'), MatchAttemptResult.matched);
    expect(session.selectWord('p3'), MatchAttemptResult.waiting);
    expect(session.selectOpposite('p3'), MatchAttemptResult.matched);

    expect(session.isComplete, isTrue);
    expect(session.completedCount, 3);
    expect(session.calculateScore(elapsedSeconds: 10), 300 - 15 + 50);

    // Reset clears progress and mistakes.
    session.reset();
    expect(session.completedCount, 0);
    expect(session.mistakes, 0);
    expect(session.isComplete, isFalse);
  });

  testWidgets('MatchingGameScreen handles match, mismatch, complete, and replay',
      (tester) async {
    final appState = AppState(
      repository: OppositeRepository(dataSource: _MatchFakeDataSource()),
      storage: InMemoryStorageService(),
    );
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MatchingGameScreen(
          appState: appState,
          pairCount: 3,
          random: Random(1),
        ),
      ),
    );

    expect(find.text('0 / 3 matched'), findsOneWidget);

    // Incorrect match.
    await tester.tap(find.text('Happy'));
    await tester.tap(find.text('Cold'));
    await tester.pump();
    expect(find.text('Not a match. Try another pair!'), findsOneWidget);

    // Match all 3 pairs correctly.
    await tester.tap(find.text('Happy'));
    await tester.tap(find.text('Sad'));
    await tester.pump();

    await tester.tap(find.text('Hot'));
    await tester.tap(find.text('Cold'));
    await tester.pump();

    await tester.tap(find.text('Big'));
    await tester.tap(find.text('Small'));
    await tester.pumpAndSettle();

    expect(find.text('All Pairs Matched!'), findsOneWidget);
    expect(find.text('Play Again'), findsOneWidget);

    await tester.tap(find.text('Play Again'));
    await tester.pump();
    expect(find.text('0 / 3 matched'), findsOneWidget);
  });
}
