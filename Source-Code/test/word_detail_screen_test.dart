import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/screens/word_detail/word_detail_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

class _DetailFakeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async {
    return const [
      LearningCategory(
        id: 'emotions',
        name: 'Emotions',
        description: 'Feelings and moods',
        iconKey: 'mood',
      ),
    ];
  }

  @override
  Future<List<OppositePair>> loadPairs() async {
    return const [
      OppositePair(
        id: 'p_happy',
        word: 'Happy',
        opposite: 'Sad',
        categoryId: 'emotions',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'She felt happy when her sister returned home.',
        exampleOpposite: 'The ending of the movie made everyone sad.',
        usageTip: 'Try delighted or downcast for richer writing.',
        wordMeaning: 'Feeling or showing pleasure, joy, or contentment.',
        oppositeMeaning: 'Feeling or showing sorrow or unhappiness.',
        wordPronunciation: '/ˈhæp.i/',
        oppositePronunciation: '/sæd/',
        wordSynonyms: ['glad', 'cheerful'],
        oppositeSynonyms: ['unhappy', 'sorrowful'],
      ),
      OppositePair(
        id: 'p_brave',
        word: 'Brave',
        opposite: 'Cowardly',
        categoryId: 'emotions',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'It was brave to speak honestly.',
        exampleOpposite: 'Blaming others is cowardly.',
        usageTip: 'Cowardly is an adjective ending in -ly.',
      ),
    ];
  }
}

void main() {
  testWidgets('WordDetailScreen shows full pair details, toggles, and related',
      (tester) async {
    final appState = AppState(
      repository: OppositeRepository(dataSource: _DetailFakeDataSource()),
      storage: InMemoryStorageService(),
    );
    await appState.initialize();
    final happyPair = appState.pairs.firstWhere((p) => p.id == 'p_happy');

    OppositePair? navigatedRelated;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: WordDetailScreen(appState: appState, pair: happyPair),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.wordDetail) {
            navigatedRelated = settings.arguments as OppositePair?;
            return MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Related Detail')),
            );
          }
          return null;
        },
      ),
    );

    expect(find.text('Happy'), findsWidgets);
    expect(find.text('Sad'), findsWidgets);
    expect(
      find.text('Feeling or showing pleasure, joy, or contentment.'),
      findsOneWidget,
    );
    expect(
      find.text('Feeling or showing sorrow or unhappiness.'),
      findsOneWidget,
    );
    expect(find.text('glad'), findsOneWidget);
    expect(find.text('unhappy'), findsOneWidget);
    expect(find.text('/ˈhæp.i/'), findsWidgets);

    // Trigger pronunciation guidance.
    await tester.tap(find.byTooltip('Pronounce Happy'));
    await tester.pump();
    expect(find.text('Happy  •  /ˈhæp.i/'), findsOneWidget);

    // Toggle favourites & studied.
    await tester.scrollUntilVisible(find.text('Add to Favourites'), 250);
    await tester.tap(find.text('Add to Favourites'));
    await tester.pump();
    expect(appState.progress.savedIds, contains('p_happy'));
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Mark Studied'));
    await tester.pump();
    expect(appState.progress.studiedIds, contains('p_happy'));
    expect(find.text('Studied'), findsOneWidget);

    // Open related opposite word pair.
    await tester.scrollUntilVisible(find.text('Related Opposite Words'), 250);
    await tester.tap(find.text('Brave'));
    await tester.pumpAndSettle();
    expect(find.text('Related Detail'), findsOneWidget);
    expect(navigatedRelated?.id, 'p_brave');
  });
}
