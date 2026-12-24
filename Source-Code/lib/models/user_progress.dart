import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/models/quiz_models.dart';

/// Offline user learning state, saved items, and app preferences.
class UserProgress {
  const UserProgress({
    this.learnerName = 'Learner',
    this.savedIds = const {},
    this.studiedIds = const {},
    this.weakIds = const {},
    this.quizHistory = const [],
    this.recentSearches = const [],
    this.streakDays = 0,
    this.dailyGoal = AppConstants.defaultDailyGoal,
    this.themeMode = ThemeMode.light,
    this.hasCompletedOnboarding = false,
    this.dailyWordDate = '',
    this.dailyWordPairId = '',
  });

  final String learnerName;
  final Set<String> savedIds;
  final Set<String> studiedIds;
  final Set<String> weakIds;
  final List<QuizResult> quizHistory;
  final List<String> recentSearches;
  final int streakDays;
  final int dailyGoal;
  final ThemeMode themeMode;
  final bool hasCompletedOnboarding;
  final String dailyWordDate;
  final String dailyWordPairId;

  UserProgress copyWith({
    String? learnerName,
    Set<String>? savedIds,
    Set<String>? studiedIds,
    Set<String>? weakIds,
    List<QuizResult>? quizHistory,
    List<String>? recentSearches,
    int? streakDays,
    int? dailyGoal,
    ThemeMode? themeMode,
    bool? hasCompletedOnboarding,
    String? dailyWordDate,
    String? dailyWordPairId,
  }) {
    return UserProgress(
      learnerName: learnerName ?? this.learnerName,
      savedIds: savedIds ?? this.savedIds,
      studiedIds: studiedIds ?? this.studiedIds,
      weakIds: weakIds ?? this.weakIds,
      quizHistory: quizHistory ?? this.quizHistory,
      recentSearches: recentSearches ?? this.recentSearches,
      streakDays: streakDays ?? this.streakDays,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      themeMode: themeMode ?? this.themeMode,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      dailyWordDate: dailyWordDate ?? this.dailyWordDate,
      dailyWordPairId: dailyWordPairId ?? this.dailyWordPairId,
    );
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final themeName = json['themeMode'] as String? ?? ThemeMode.light.name;
    return UserProgress(
      learnerName: json['learnerName'] as String? ?? 'Learner',
      savedIds: (json['savedIds'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toSet(),
      studiedIds: (json['studiedIds'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toSet(),
      weakIds: (json['weakIds'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toSet(),
      quizHistory: (json['quizHistory'] as List<dynamic>? ?? const [])
          .map((item) => QuizResult.fromJson(item as Map<String, dynamic>))
          .toList(),
      recentSearches: (json['recentSearches'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(),
      streakDays: json['streakDays'] as int? ?? 0,
      dailyGoal: json['dailyGoal'] as int? ?? AppConstants.defaultDailyGoal,
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == themeName,
        orElse: () => ThemeMode.light,
      ),
      hasCompletedOnboarding:
          json['hasCompletedOnboarding'] as bool? ?? false,
      dailyWordDate: json['dailyWordDate'] as String? ?? '',
      dailyWordPairId: json['dailyWordPairId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'learnerName': learnerName,
      'savedIds': savedIds.toList(),
      'studiedIds': studiedIds.toList(),
      'weakIds': weakIds.toList(),
      'quizHistory': quizHistory.map((item) => item.toJson()).toList(),
      'recentSearches': recentSearches,
      'streakDays': streakDays,
      'dailyGoal': dailyGoal,
      'themeMode': themeMode.name,
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'dailyWordDate': dailyWordDate,
      'dailyWordPairId': dailyWordPairId,
    };
  }
}
