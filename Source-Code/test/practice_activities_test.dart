import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/screens/practice/practice_activity_screen.dart';
import 'package:oppora/screens/practice/practice_hub_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/practice_generator.dart';
import 'package:oppora/services/storage_service.dart';

class _PracticeFakeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async => const [
        LearningCategory(
          id: 'emotions',
          name: 'Emotions',
          description: 'Feelings',
          iconKey: 'mood',
        ),
      ];

  @override
  Future<List<OppositePair>> loadPairs() async => const [
        OppositePair(
          id: 'p1',
          word: 'Happy',
          opposite: 'Sad',
          categoryId: 'emotions',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.beginner,
          exampleWord: 'She felt happy.',
          exampleOpposite: 'He felt sad.',
          usageTip: 'Mood pair.',
          wordMeaning: 'Feeling joy.',
          oppositeMeaning: 'Feeling sorrow.',
        ),
        OppositePair(
          id: 'p2',
          word: 'Brave',
          opposite: 'Cowardly',
          categoryId: 'emotions',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.beginner,
          exampleWord: 'A brave act.',
          exampleOpposite: 'A cowardly choice.',
          usageTip: 'Courage pair.',
        ),
        OppositePair(
          id: 'p3',
          word: 'Calm',
          opposite: 'Anxious',
          categoryId: 'emotions',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.intermediate,
          exampleWord: 'Stay calm.',
          exampleOpposite: 'Feel anxious.',
          usageTip: 'Peace pair.',
        ),
        OppositePair(
          id: 'p4',
          word: 'Kind',
          opposite: 'Cruel',
          categoryId: 'emotions',
          partOfSpeech: 'adjective',
          difficulty: WordDifficulty.beginner,
          exampleWord: 'Be kind.',
          exampleOpposite: 'Never cruel.',
          usageTip: 'Behavior pair.',
        ),
      ];
}

void main() {
  test('PracticeGenerator creates valid questions for all 5 activity types',
      () async {
    final pairs = await _PracticeFakeDataSource().loadPairs();
    final generator = PracticeGenerator(random: Random(7));

    for (final type in PracticeActivityType.values) {
      final questions = generator.generateQuestions(
        activityType: type,
        pairs: pairs,
        count: 3,
      );
      expect(questions.length, 3, reason: 'Failed count for $type');
      for (final q in questions) {
        expect(q.options, contains(q.correctAnswer));
        expect(q.options.toSet().length, q.options.length);
        if (type == PracticeActivityType.trueOrFalse) {
          expect(q.options, ['True', 'False']);
        } else {
          expect(q.options.length, 4);
        }
      }
    }
  });

  testWidgets('PracticeActivityScreen gives immediate feedback and next button',
      (tester) async {
    final appState = AppState(
      repository: OppositeRepository(dataSource: _PracticeFakeDataSource()),
      storage: InMemoryStorageService(),
    );
    await appState.initialize();
    final generator = PracticeGenerator(random: Random(1));
    final firstQuestion = generator.generateQuestions(
      activityType: PracticeActivityType.multipleChoice,
      pairs: appState.pairs,
      count: 2,
    ).first;
    final wrongOption = firstQuestion.options
        .firstWhere((opt) => opt != firstQuestion.correctAnswer);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: PracticeActivityScreen(
          appState: appState,
          activityType: PracticeActivityType.multipleChoice,
          questionCount: 2,
          generator: PracticeGenerator(random: Random(1)),
        ),
        routes: {
          AppRoutes.quizResults: (_) =>
              const Scaffold(body: Text('Results Route')),
        },
      ),
    );

    expect(find.text('Question 1 of 2'), findsOneWidget);
    await tester.tap(find.text(wrongOption));
    await tester.pump();

    expect(find.text('Not quite right'), findsOneWidget);
    expect(
      find.text('Correct answer: ${firstQuestion.correctAnswer}'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('Next Question'), 200);
    expect(find.text('Next Question'), findsOneWidget);

    await tester.tap(find.text('Next Question'));
    await tester.pump();
    expect(find.text('Question 2 of 2'), findsOneWidget);
  });

  testWidgets('PracticeHubScreen displays all 5 practice activities',
      (tester) async {
    final appState = AppState(
      repository: OppositeRepository(dataSource: _PracticeFakeDataSource()),
      storage: InMemoryStorageService(),
    );
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: PracticeHubScreen(appState: appState),
      ),
    );

    for (final type in PracticeActivityType.values) {
      await tester.scrollUntilVisible(find.text(type.title), 200);
      expect(find.text(type.title), findsOneWidget);
    }
  });
}
