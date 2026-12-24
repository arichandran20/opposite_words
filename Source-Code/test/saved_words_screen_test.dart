import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/screens/saved/saved_words_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SavedFakeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async {
    return const [
      LearningCategory(
        id: 'emotions',
        name: 'Emotions',
        description: 'Feelings',
        iconKey: 'mood',
      ),
    ];
  }

  @override
  Future<List<OppositePair>> loadPairs() async {
    return const [
      OppositePair(
        id: 'p1',
        word: 'Happy',
        opposite: 'Sad',
        categoryId: 'emotions',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'She felt happy.',
        exampleOpposite: 'He felt sad.',
        usageTip: 'Mood words.',
        wordMeaning: 'Feeling joy or pleasure.',
        oppositeMeaning: 'Feeling sorrow or unhappiness.',
      ),
    ];
  }
}

void main() {
  testWidgets('SavedWordsScreen shows empty state, saved meanings, undo, and detail navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorageService();
    final appState = AppState(
      repository: OppositeRepository(dataSource: _SavedFakeDataSource()),
      storage: storage,
    );
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: SavedWordsScreen(appState: appState),
        routes: {
          AppRoutes.wordDetail: (_) =>
              const Scaffold(body: Text('Detail Opened')),
        },
      ),
    );

    expect(find.text('No saved words yet'), findsOneWidget);

    await appState.toggleSaved('p1');
    await tester.pumpAndSettle();

    expect(find.text('Happy'), findsOneWidget);
    expect(find.text('Happy: Feeling joy or pleasure.'), findsOneWidget);
    expect(find.text('Sad: Feeling sorrow or unhappiness.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pumpAndSettle();
    expect(find.text('No saved words yet'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Happy'), findsOneWidget);

    await tester.tap(find.text('Happy'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Opened'), findsOneWidget);
  });

  test('Favourites persist across simulated app restarts via SharedPreferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    final firstSession = AppState(
      repository: OppositeRepository(dataSource: _SavedFakeDataSource()),
      storage: SharedPreferencesStorageService(),
    );
    await firstSession.initialize();
    await firstSession.toggleSaved('p1');

    // Simulate closing and reopening the app with a fresh AppState instance.
    final reopenedSession = AppState(
      repository: OppositeRepository(dataSource: _SavedFakeDataSource()),
      storage: SharedPreferencesStorageService(),
    );
    await reopenedSession.initialize();

    expect(reopenedSession.progress.savedIds, contains('p1'));
  });
}
