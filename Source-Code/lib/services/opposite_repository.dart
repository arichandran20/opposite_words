import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';

/// Coordinates offline lookup, alphabetical ordering, filtering, and search.
class OppositeRepository {
  OppositeRepository({required this.dataSource});

  final OppositeDataSource dataSource;

  List<LearningCategory> _categories = const [];
  List<OppositePair> _pairs = const [];

  List<LearningCategory> get categories => _categories;
  List<OppositePair> get pairs => _pairs;

  Future<void> load() async {
    _categories = await dataSource.loadCategories();
    final loaded = await dataSource.loadPairs();
    _pairs = _sortAlphabetically(loaded);
  }

  List<OppositePair> alphabetical({String? categoryId}) {
    final source = categoryId == null ? _pairs : byCategory(categoryId);
    return _sortAlphabetically(source);
  }

  /// Searches by original word and opposite, ignoring case and ranking
  /// exact and prefix matches before partial matches.
  List<OppositePair> search(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _pairs;
    }

    int scorePair(OppositePair pair) {
      final word = pair.word.toLowerCase();
      final opposite = pair.opposite.toLowerCase();
      if (word == normalized || opposite == normalized) {
        return 0;
      }
      if (word.startsWith(normalized) || opposite.startsWith(normalized)) {
        return 1;
      }
      if (word.contains(normalized) || opposite.contains(normalized)) {
        return 2;
      }
      return -1;
    }

    final matches = _pairs
        .map((pair) => (pair: pair, score: scorePair(pair)))
        .where((entry) => entry.score >= 0)
        .toList();

    matches.sort((a, b) {
      final rankCompare = a.score.compareTo(b.score);
      if (rankCompare != 0) {
        return rankCompare;
      }
      return a.pair.word.toLowerCase().compareTo(b.pair.word.toLowerCase());
    });

    return matches.map((entry) => entry.pair).toList();
  }

  List<OppositePair> byCategory(String categoryId) {
    return _pairs.where((pair) => pair.categoryId == categoryId).toList();
  }

  /// Returns related opposite pairs from the same category, prioritizing
  /// matching difficulty and part of speech for easier beginner discovery.
  List<OppositePair> relatedPairs(OppositePair pair, {int limit = 4}) {
    final candidates = _pairs
        .where((item) => item.id != pair.id && item.categoryId == pair.categoryId)
        .toList();

    candidates.sort((a, b) {
      final aScore = (a.difficulty == pair.difficulty ? 0 : 2) +
          (a.partOfSpeech == pair.partOfSpeech ? 0 : 1);
      final bScore = (b.difficulty == pair.difficulty ? 0 : 2) +
          (b.partOfSpeech == pair.partOfSpeech ? 0 : 1);
      final rankCompare = aScore.compareTo(bScore);
      if (rankCompare != 0) {
        return rankCompare;
      }
      return a.word.toLowerCase().compareTo(b.word.toLowerCase());
    });

    return candidates.take(limit).toList();
  }

  String categoryNameById(String categoryId) {
    for (final category in _categories) {
      if (category.id == categoryId) {
        return category.name;
      }
    }
    return categoryId;
  }

  List<OppositePair> _sortAlphabetically(List<OppositePair> list) {
    final sorted = List<OppositePair>.from(list);
    sorted.sort(
      (a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()),
    );
    return sorted;
  }
}
