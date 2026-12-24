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
        id: 'emotions',
        name: 'Emotions',
        description: 'Feelings and moods like Happy/Sad and Love/Hate.',
        iconKey: 'mood',
      ),
      LearningCategory(
        id: 'size',
        name: 'Size',
        description: 'Dimensions and scale like Big/Small and Tall/Short.',
        iconKey: 'straighten',
      ),
      LearningCategory(
        id: 'nature',
        name: 'Nature',
        description: 'Weather and elements like Hot/Cold and Wet/Dry.',
        iconKey: 'eco',
      ),
      LearningCategory(
        id: 'speed',
        name: 'Speed',
        description: 'Pace and motion like Fast/Slow and Quick/Slow.',
        iconKey: 'speed',
      ),
      LearningCategory(
        id: 'actions',
        name: 'Actions',
        description: 'Opposite verbs like Accept/Reject and Begin/End.',
        iconKey: 'bolt',
      ),
      LearningCategory(
        id: 'qualities',
        name: 'Qualities',
        description: 'Traits and standards like Good/Bad and Strong/Weak.',
        iconKey: 'star',
      ),
      LearningCategory(
        id: 'time',
        name: 'Time',
        description: 'Order and duration like Early/Late and Before/After.',
        iconKey: 'schedule',
      ),
      LearningCategory(
        id: 'position',
        name: 'Position',
        description: 'Direction and place like Above/Below and Inside/Outside.',
        iconKey: 'place',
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
