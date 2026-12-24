import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';

/// Contract for loading opposite-word learning material offline.
abstract class OppositeDataSource {
  Future<List<LearningCategory>> loadCategories();
  Future<List<OppositePair>> loadPairs();
}

/// Loads Oppora's curated offline dictionary from bundled JSON assets.
class LocalOppositeDataSource implements OppositeDataSource {
  LocalOppositeDataSource({
    this.assetPath = AppConstants.oppositesAssetPath,
    Future<String> Function(String path)? jsonLoader,
  }) : _jsonLoader = jsonLoader ?? rootBundle.loadString;

  final String assetPath;
  final Future<String> Function(String path) _jsonLoader;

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
    final raw = await _jsonLoader(assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => OppositePair.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
