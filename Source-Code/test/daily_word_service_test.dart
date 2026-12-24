import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/daily_word_service.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

class _DailyFakeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async => const [];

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
        exampleWord: 'Happy child.',
        exampleOpposite: 'Sad song.',
        usageTip: 'Mood pair.',
      ),
      OppositePair(
        id: 'p2',
        word: 'Bright',
        opposite: 'Dim',
        categoryId: 'nature',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'Bright sun.',
        exampleOpposite: 'Dim room.',
        usageTip: 'Light pair.',
      ),
      OppositePair(
        id: 'p3',
        word: 'Fast',
        opposite: 'Slow',
        categoryId: 'speed',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'Fast train.',
        exampleOpposite: 'Slow walk.',
        usageTip: 'Speed pair.',
      ),
    ];
  }
}

void main() {
  test('DailyWordService stays consistent on the same day and changes next day',
      () async {
    final storage = InMemoryStorageService();
    final repo = OppositeRepository(dataSource: _DailyFakeDataSource());
    DateTime currentNow = DateTime(2026, 12, 24, 9, 0);

    final morningState = AppState(
      repository: repo,
      storage: storage,
      clock: () => currentNow,
    );
    await morningState.initialize();

    final morningPair = morningState.dailyWord;
    expect(morningPair, isNotNull);
    expect(morningState.progress.dailyWordDate, '2026-12-24');
    expect(morningState.progress.dailyWordPairId, morningPair!.id);

    // Later the same calendar day (reopening the app) must keep the same word.
    currentNow = DateTime(2026, 12, 24, 21, 45);
    final eveningState = AppState(
      repository: OppositeRepository(dataSource: _DailyFakeDataSource()),
      storage: storage,
      clock: () => currentNow,
    );
    await eveningState.initialize();
    expect(eveningState.dailyWord?.id, morningPair.id);
    expect(eveningState.progress.dailyWordDate, '2026-12-24');

    // Next calendar day must pick a different word and update local storage.
    currentNow = DateTime(2026, 12, 25, 8, 15);
    await eveningState.refreshDailyWord();
    expect(eveningState.progress.dailyWordDate, '2026-12-25');
    expect(eveningState.dailyWord?.id, isNot(morningPair.id));
    expect(
      (await storage.loadProgress()).dailyWordPairId,
      eveningState.dailyWord?.id,
    );
  });

  test('DailyWordService returns null when pair list is empty', () {
    const service = DailyWordService();
    final result = service.resolveDailyWord(
      pairs: const [],
      date: DateTime(2026, 12, 24),
      lastStoredDate: '',
      lastStoredPairId: '',
    );
    expect(result, isNull);
  });
}
