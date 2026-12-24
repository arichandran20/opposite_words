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

  List<OppositePair> search(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _pairs;
    }
    return _pairs.where((pair) {
      return pair.word.toLowerCase().contains(normalized) ||
          pair.opposite.toLowerCase().contains(normalized) ||
          pair.exampleWord.toLowerCase().contains(normalized) ||
          pair.exampleOpposite.toLowerCase().contains(normalized);
    }).toList();
  }

  List<OppositePair> byCategory(String categoryId) {
    return _pairs.where((pair) => pair.categoryId == categoryId).toList();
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
