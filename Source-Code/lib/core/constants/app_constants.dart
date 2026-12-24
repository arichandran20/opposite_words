/// Application-wide constants for Oppora.
abstract final class AppConstants {
  static const String appName = 'Oppora';
  static const String appTagline = 'Learn Opposites, Expand Your Vocabulary.';
  static const String oppositesAssetPath = 'assets/data/opposites.json';

  static const int defaultDailyGoal = 10;
  static const int defaultQuizLength = 10;

  // Storage keys (used when SharedPreferences backing is connected).
  static const String keyProgress = 'oppora_user_progress_v1';
}
