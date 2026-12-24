import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/screens/quiz/quiz_screen.dart';
import 'package:oppora/screens/quiz_results/quiz_results_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/practice_generator.dart';
import 'package:oppora/services/storage_service.dart';

void main() {
  Future<AppState> createStateWithFullDataset() async {
    final jsonContent = File('assets/data/opposites.json').readAsStringSync();
    final state = AppState(
      repository: OppositeRepository(
        dataSource: LocalOppositeDataSource(
          jsonLoader: (_) async => jsonContent,
        ),
      ),
      storage: InMemoryStorageService(),
    );
    await state.initialize();
    return state;
  }

  testWidgets(
      'QuizScreen runs 10 questions, locks multiple taps, scores, and completes',
      (tester) async {
    final appState = await createStateWithFullDataset();
    final expectedQuestions = PracticeGenerator(random: Random(42))
        .generateQuestions(
          activityType: PracticeActivityType.multipleChoice,
          pairs: appState.pairs,
          count: 10,
        );

    expect(expectedQuestions.length, 10);
    for (final q in expectedQuestions) {
      expect(q.options.length, 4);
      expect(q.correctAnswer, q.pair.opposite);
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: QuizScreen(
          appState: appState,
          generator: PracticeGenerator(random: Random(42)),
        ),
        routes: {
          AppRoutes.quizResults: (_) => QuizResultsScreen(appState: appState),
        },
      ),
    );

    for (int i = 0; i < expectedQuestions.length; i++) {
      final q = expectedQuestions[i];
      expect(find.text('Question ${i + 1} of 10'), findsOneWidget);

      if (i == 0) {
        // Answer question 1 correctly, then attempt a second tap on a wrong option.
        await tester.tap(find.text(q.pair.opposite));
        await tester.pump();
        expect(find.text('Correct!'), findsOneWidget);
        expect(find.text('Score: 1/10'), findsOneWidget);

        final wrongOpt = q.options.firstWhere((o) => o != q.pair.opposite);
        await tester.tap(find.text(wrongOpt));
        await tester.pump();
        // Score must remain locked at 1/10.
        expect(find.text('Score: 1/10'), findsOneWidget);
      } else if (i == 1) {
        // Answer question 2 incorrectly and confirm feedback shows correct antonym.
        final wrongOpt = q.options.firstWhere((o) => o != q.pair.opposite);
        await tester.tap(find.text(wrongOpt));
        await tester.pump();
        expect(find.text('Incorrect'), findsOneWidget);
        expect(
          find.text('Correct answer: ${q.pair.opposite} (${q.pair.word} ↔ ${q.pair.opposite}).'),
          findsOneWidget,
        );
      } else {
        await tester.tap(find.text(q.pair.opposite));
        await tester.pump();
      }

      final nextLabel = i == 9 ? 'Finish Quiz' : 'Next Question';
      await tester.scrollUntilVisible(find.text(nextLabel), 200);
      await tester.tap(find.text(nextLabel));
      await tester.pumpAndSettle();
    }

    expect(find.text('Quiz Complete'), findsOneWidget);
    expect(find.text('9 / 10'), findsOneWidget);
    expect(find.text('90% Accuracy'), findsOneWidget);
    expect(appState.progress.quizHistory.length, 1);
    expect(appState.progress.quizHistory.first.correctCount, 9);
  });
}
