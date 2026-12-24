import 'package:flutter/material.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/models/quiz_models.dart';
import 'package:oppora/models/user_progress.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

/// Central reactive state controller for Oppora.
class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.storage,
  });

  final OppositeRepository repository;
  final StorageService storage;

  UserProgress _progress = const UserProgress();
  bool _isReady = false;

  UserProgress get progress => _progress;
  bool get isReady => _isReady;
  List<LearningCategory> get categories => repository.categories;
  List<OppositePair> get pairs => repository.pairs;

  Future<void> initialize() async {
    await repository.load();
    _progress = await storage.loadProgress();
    _isReady = true;
    notifyListeners();
  }

  Future<void> toggleSaved(String pairId) async {
    final updated = Set<String>.from(_progress.savedIds);
    if (!updated.add(pairId)) {
      updated.remove(pairId);
    }
    _progress = _progress.copyWith(savedIds: updated);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> toggleStudied(String pairId) async {
    final updated = Set<String>.from(_progress.studiedIds);
    if (!updated.add(pairId)) {
      updated.remove(pairId);
    }
    _progress = _progress.copyWith(studiedIds: updated);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> recordQuizResult(QuizResult result) async {
    final history = [result, ..._progress.quizHistory];
    final weak = Set<String>.from(_progress.weakIds)
      ..addAll(result.missedPairIds);
    _progress = _progress.copyWith(quizHistory: history, weakIds: weak);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _progress = _progress.copyWith(themeMode: mode);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_progress.hasCompletedOnboarding) {
      return;
    }
    _progress = _progress.copyWith(hasCompletedOnboarding: true);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> addRecentSearch(String query, {int maxItems = 8}) async {
    final cleaned = query.trim();
    if (cleaned.isEmpty) {
      return;
    }
    final normalized = cleaned.toLowerCase();
    final updated = [
      cleaned,
      ..._progress.recentSearches
          .where((item) => item.toLowerCase() != normalized),
    ].take(maxItems).toList();
    _progress = _progress.copyWith(recentSearches: updated);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> removeRecentSearch(String query) async {
    final normalized = query.toLowerCase();
    final updated = _progress.recentSearches
        .where((item) => item.toLowerCase() != normalized)
        .toList();
    _progress = _progress.copyWith(recentSearches: updated);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> clearRecentSearches() async {
    if (_progress.recentSearches.isEmpty) {
      return;
    }
    _progress = _progress.copyWith(recentSearches: const []);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    await storage.clearProgress();
    _progress = const UserProgress();
    notifyListeners();
  }
}
