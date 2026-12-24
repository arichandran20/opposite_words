import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';

/// Contract for loading opposite-word learning material offline.
abstract class OppositeDataSource {
  Future<List<LearningCategory>> loadCategories();
  Future<List<OppositePair>> loadPairs();
}

/// Default local data source stub.
///
/// The full curated JSON asset (`assets/data/opposites.json`) will be loaded
/// in the data milestone.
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
    return const [];
  }
}
