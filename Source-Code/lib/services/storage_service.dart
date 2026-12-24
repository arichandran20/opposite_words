import 'dart:convert';

import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/models/user_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline persistence contract for Oppora user progress and preferences.
abstract class StorageService {
  Future<UserProgress> loadProgress();
  Future<void> saveProgress(UserProgress progress);
  Future<void> clearProgress();
}

/// Persistent offline storage backed by `shared_preferences`.
class SharedPreferencesStorageService implements StorageService {
  SharedPreferencesStorageService({this.storageKey = AppConstants.keyProgress});

  final String storageKey;

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<UserProgress> loadProgress() async {
    final prefs = await _prefs();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return const UserProgress();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserProgress.fromJson(decoded);
    } on FormatException {
      return const UserProgress();
    } on TypeError {
      return const UserProgress();
    }
  }

  @override
  Future<void> saveProgress(UserProgress progress) async {
    final prefs = await _prefs();
    await prefs.setString(storageKey, jsonEncode(progress.toJson()));
  }

  @override
  Future<void> clearProgress() async {
    final prefs = await _prefs();
    await prefs.remove(storageKey);
  }
}

/// Temporary in-memory implementation used for fast unit and widget tests.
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
