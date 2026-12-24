import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/screens/search/word_search_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

class _SearchFakeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async {
    return const [
      LearningCategory(
        id: 'emotions',
        name: 'Emotions',
        description: 'Feelings',
        iconKey: 'mood',
      ),
      LearningCategory(
        id: 'nature',
        name: 'Nature',
        description: 'Weather',
        iconKey: 'eco',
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
        exampleWord: 'She felt happy today.',
        exampleOpposite: 'He felt sad yesterday.',
        usageTip: 'Everyday mood words.',
      ),
      OppositePair(
        id: 'p2',
        word: 'Bright',
        opposite: 'Dim',
        categoryId: 'nature',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'The sun is bright.',
        exampleOpposite: 'The lamp is dim.',
        usageTip: 'Light words.',
      ),
    ];
  }
}

void main() {
  Future<AppState> createState() async {
    final state = AppState(
      repository: OppositeRepository(dataSource: _SearchFakeDataSource()),
      storage: InMemoryStorageService(),
    );
    await state.initialize();
    return state;
  }

  testWidgets('Search matches word and opposite case-insensitively',
      (tester) async {
    final appState = await createState();
    OppositePair? openedPair;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: WordSearchScreen(appState: appState, autofocus: false),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.wordDetail) {
            openedPair = settings.arguments as OppositePair?;
            return MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Word Detail Screen')),
            );
          }
          return null;
        },
      ),
    );

    // Match by original word with mixed case.
    await tester.enterText(find.byType(TextField), 'hApPy');
    await tester.pump();
    expect(find.text('1 matching pair for "hApPy"'), findsOneWidget);
    expect(find.text('Happy'), findsOneWidget);
    expect(find.text('Sad'), findsOneWidget);

    // Match by opposite word in uppercase.
    await tester.enterText(find.byType(TextField), 'DIM');
    await tester.pump();
    expect(find.text('1 matching pair for "DIM"'), findsOneWidget);
    expect(find.text('Bright'), findsOneWidget);

    // Open detail saves recent search.
    await tester.tap(find.text('Bright'));
    await tester.pumpAndSettle();
    expect(find.text('Word Detail Screen'), findsOneWidget);
    expect(openedPair?.id, 'p2');
    expect(appState.progress.recentSearches, contains('DIM'));
  });

  testWidgets('Search handles no results, clear button, and recent searches',
      (tester) async {
    final appState = await createState();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: WordSearchScreen(appState: appState, autofocus: false),
      ),
    );

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(find.text('No results for "zzzz"'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(find.text('Recent Searches'), findsOneWidget);
    expect(find.text('zzzz'), findsOneWidget);

    await tester.tap(find.text('Clear all'));
    await tester.pump();
    expect(find.text('Recent Searches'), findsNothing);
  });
}
