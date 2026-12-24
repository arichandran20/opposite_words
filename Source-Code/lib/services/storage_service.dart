import 'package:oppora/models/user_progress.dart';

/// Offline persistence contract for Oppora user progress and preferences.
abstract class StorageService {
  Future<UserProgress> loadProgress();
  Future<void> saveProgress(UserProgress progress);
  Future<void> clearProgress();
}

/// Temporary in-memory implementation used for architecture wiring and tests.
///
/// Will be backed by `shared_preferences` in the persistence milestone.
class InMemoryStorageService implements StorageService {
  UserProgress _cached = const UserProgress();

  @override
  Future<UserProgress> loadProgress() async => _cached;

  @override
  Future<void> saveProgress(UserProgress progress) async {
    _cached = progress;
  }

  @override
  Future<void> clearProgress() async {
    _cached = const UserProgress();
  }
}
