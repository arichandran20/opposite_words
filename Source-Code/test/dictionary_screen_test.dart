import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/screens/dictionary/dictionary_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

class _FakeDataSource implements OppositeDataSource {
  _FakeDataSource(this._pairs);

  final List<OppositePair> _pairs;

  @override
  Future<List<LearningCategory>> loadCategories() async {
    return const [
      LearningCategory(
        id: 'daily_life',
        name: 'Daily Life',
        description: 'Everyday terms',
        iconKey: 'home',
      ),
      LearningCategory(
        id: 'nature',
        name: 'Nature',
        description: 'Weather & earth',
        iconKey: 'eco',
      ),
    ];
  }

  @override
  Future<List<OppositePair>> loadPairs() async => _pairs;
}

void main() {
  const samplePairs = [
    OppositePair(
      id: 'p1',
      word: 'Warm',
      opposite: 'Cool',
      categoryId: 'nature',
      partOfSpeech: 'adjective',
      difficulty: WordDifficulty.beginner,
      exampleWord: 'Warm tea.',
      exampleOpposite: 'Cool water.',
      usageTip: 'Temperature words.',
    ),
    OppositePair(
      id: 'p2',
      word: 'Ancient',
      opposite: 'Modern',
      categoryId: 'daily_life',
      partOfSpeech: 'adjective',
      difficulty: WordDifficulty.beginner,
      exampleWord: 'Ancient wall.',
      exampleOpposite: 'Modern glass.',
      usageTip: 'History words.',
    ),
    OppositePair(
      id: 'p3',
      word: 'Bright',
      opposite: 'Dim',
      categoryId: 'nature',
      partOfSpeech: 'adjective',
      difficulty: WordDifficulty.beginner,
      exampleWord: 'Bright lamp.',
      exampleOpposite: 'Dim corner.',
      usageTip: 'Light words.',
    ),
  ];

  testWidgets('Dictionary sorts alphabetically, filters, paginates, and opens detail',
      (tester) async {
    final state = AppState(
      repository: OppositeRepository(dataSource: _FakeDataSource(samplePairs)),
      storage: InMemoryStorageService(),
    );
    await state.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DictionaryScreen(appState: state, pageSize: 2),
        routes: {
          AppRoutes.wordDetail: (_) => const Scaffold(body: Text('Detail Page')),
          AppRoutes.search: (_) => const Scaffold(body: Text('Search Page')),
        },
      ),
    );

    expect(find.text('Showing 2 of 3 words'), findsOneWidget);
    expect(find.text('Ancient'), findsOneWidget);
    expect(find.text('Bright'), findsOneWidget);
    expect(find.text('Warm'), findsNothing);

    await tester.tap(find.text('Load more (1 remaining)'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 3 of 3 words'), findsOneWidget);
    expect(find.text('Warm'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Nature'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 2 of 2 words'), findsOneWidget);
    expect(find.text('Ancient'), findsNothing);

    await tester.tap(find.text('Bright'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Page'), findsOneWidget);
  });

  testWidgets('Dictionary displays empty state when no words exist',
      (tester) async {
    final state = AppState(
      repository: OppositeRepository(dataSource: _FakeDataSource(const [])),
      storage: InMemoryStorageService(),
    );
    await state.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DictionaryScreen(appState: state),
      ),
    );

    expect(find.text('No opposite words found'), findsOneWidget);
  });
}
