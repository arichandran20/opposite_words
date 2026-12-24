import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';

/// Contract for loading opposite-word learning material offline.
abstract class OppositeDataSource {
  Future<List<LearningCategory>> loadCategories();
  Future<List<OppositePair>> loadPairs();
}

/// Default local data source with initial sample pairs.
///
/// Will be expanded to load the full curated `assets/data/opposites.json`
/// dataset in the dictionary data milestone.
class LocalOppositeDataSource implements OppositeDataSource {
  @override
  Future<List<LearningCategory>> loadCategories() async {
    return const [
      LearningCategory(
        id: 'daily_life',
        name: 'Daily Life',
        description: 'Everyday words used at home and in conversation.',
        iconKey: 'home',
      ),
      LearningCategory(
        id: 'emotions',
        name: 'Emotions',
        description: 'Express feelings, moods, and attitudes clearly.',
        iconKey: 'mood',
      ),
      LearningCategory(
        id: 'nature',
        name: 'Nature',
        description: 'Weather, landscapes, and the physical world.',
        iconKey: 'eco',
      ),
      LearningCategory(
        id: 'school_work',
        name: 'School & Work',
        description: 'Vocabulary for study, planning, and tasks.',
        iconKey: 'school',
      ),
      LearningCategory(
        id: 'actions',
        name: 'Actions',
        description: 'Common verbs and opposite movements.',
        iconKey: 'bolt',
      ),
      LearningCategory(
        id: 'descriptors',
        name: 'Descriptors',
        description: 'Adjectives for size, quality, and appearance.',
        iconKey: 'tune',
      ),
    ];
  }

  @override
  Future<List<OppositePair>> loadPairs() async {
    return const [
      OppositePair(
        id: 'pair_001',
        word: 'Generous',
        opposite: 'Selfish',
        categoryId: 'emotions',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.intermediate,
        exampleWord: 'She was generous with her time and helped every student.',
        exampleOpposite: 'He made a selfish choice and refused to share the notes.',
        usageTip: 'Use "generous" for willingness to give time, help, or money.',
      ),
      OppositePair(
        id: 'pair_002',
        word: 'Bright',
        opposite: 'Dim',
        categoryId: 'nature',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'The morning sun filled the room with bright light.',
        exampleOpposite: 'We switched to a dim lamp before going to sleep.',
        usageTip: '"Dim" describes soft or low light, while "bright" describes strong light.',
      ),
      OppositePair(
        id: 'pair_003',
        word: 'Ancient',
        opposite: 'Modern',
        categoryId: 'daily_life',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'They visited an ancient temple built centuries ago.',
        exampleOpposite: 'The museum sits beside a modern glass library.',
        usageTip: 'Use "ancient" for very old history and "modern" for present-day design.',
      ),
      OppositePair(
        id: 'pair_004',
        word: 'Expand',
        opposite: 'Shrink',
        categoryId: 'actions',
        partOfSpeech: 'verb',
        difficulty: WordDifficulty.intermediate,
        exampleWord: 'Daily reading will expand your vocabulary steadily.',
        exampleOpposite: 'Wool sweaters may shrink if washed in hot water.',
        usageTip: 'Both verbs work for physical size as well as abstract ideas.',
      ),
      OppositePair(
        id: 'pair_005',
        word: 'Complex',
        opposite: 'Simple',
        categoryId: 'school_work',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.intermediate,
        exampleWord: 'The puzzle looked complex at first glance.',
        exampleOpposite: 'A simple diagram made the concept easy to remember.',
        usageTip: 'Contrast "complex" (many parts) with "simple" (easy to understand).',
      ),
      OppositePair(
        id: 'pair_006',
        word: 'Polite',
        opposite: 'Rude',
        categoryId: 'daily_life',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'A polite greeting sets a warm tone for any conversation.',
        exampleOpposite: 'Interrupting someone mid-sentence can sound rude.',
        usageTip: 'Helpful for describing both spoken tone and everyday behavior.',
      ),
      OppositePair(
        id: 'pair_007',
        word: 'Accept',
        opposite: 'Refuse',
        categoryId: 'actions',
        partOfSpeech: 'verb',
        difficulty: WordDifficulty.beginner,
        exampleWord: 'She decided to accept the invitation to speak.',
        exampleOpposite: 'He had to refuse the offer due to travel plans.',
        usageTip: 'Be careful not to confuse "accept" (receive) with "except" (exclude).',
      ),
      OppositePair(
        id: 'pair_008',
        word: 'Scarce',
        opposite: 'Abundant',
        categoryId: 'descriptors',
        partOfSpeech: 'adjective',
        difficulty: WordDifficulty.advanced,
        exampleWord: 'Fresh water is scarce during a long drought.',
        exampleOpposite: 'Rainforests support abundant plant and animal life.',
        usageTip: 'Use "abundant" when something is plentiful in quantity.',
      ),
    ];
  }
}
