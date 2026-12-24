import 'package:oppora/models/opposite_pair.dart';

/// Practice activities supported by Oppora.
enum PracticeActivityType {
  matchOpposite,
  fillInBlank,
  multipleChoice,
  identifyOpposite,
  trueOrFalse;

  String get title => switch (this) {
        PracticeActivityType.matchOpposite => 'Match the Opposite',
        PracticeActivityType.fillInBlank => 'Fill in the Missing Opposite',
        PracticeActivityType.multipleChoice => 'Choose the Correct Answer',
        PracticeActivityType.identifyOpposite => 'Identify the Opposite Word',
        PracticeActivityType.trueOrFalse => 'True or False',
      };

  String get subtitle => switch (this) {
        PracticeActivityType.matchOpposite =>
          'Pair each word with its matching antonym.',
        PracticeActivityType.fillInBlank =>
          'Complete each sentence with the right opposite word.',
        PracticeActivityType.multipleChoice =>
          'Pick the best opposite from four clear options.',
        PracticeActivityType.identifyOpposite =>
          'Spot the exact opposite word quickly.',
        PracticeActivityType.trueOrFalse =>
          'Decide if the shown word pair is truly opposite.',
      };

  String get instruction => switch (this) {
        PracticeActivityType.matchOpposite =>
          'Tap the word that matches the opposite of the word shown below.',
        PracticeActivityType.fillInBlank =>
          'Read the sentence and choose the missing opposite word.',
        PracticeActivityType.multipleChoice =>
          'Choose the correct opposite word from the options below.',
        PracticeActivityType.identifyOpposite =>
          'Identify which word means the opposite of the highlighted word.',
        PracticeActivityType.trueOrFalse =>
          'Tap True if these two words are opposites, or False if they are not.',
      };

  static PracticeActivityType fromName(String? value) {
    if (value == 'matchPairs') {
      return PracticeActivityType.matchOpposite;
    }
    return PracticeActivityType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => PracticeActivityType.multipleChoice,
    );
  }
}

/// Unified question model used across all five Oppora practice activities.
class PracticeQuestion {
  const PracticeQuestion({
    required this.activityType,
    required this.pair,
    required this.instruction,
    required this.promptText,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.highlightWord,
    this.secondaryLabel,
  });

  final PracticeActivityType activityType;
  final OppositePair pair;
  final String instruction;
  final String promptText;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String? highlightWord;
  final String? secondaryLabel;
}

/// A single multiple-choice question generated from an [OppositePair].
class QuizQuestion {
  const QuizQuestion({
    required this.pair,
    required this.promptWord,
    required this.correctAnswer,
    required this.options,
  });

  final OppositePair pair;
  final String promptWord;
  final String correctAnswer;
  final List<String> options;
}

/// Recorded response for one quiz question.
class QuizAnswer {
  const QuizAnswer({
    required this.pairId,
    required this.selectedOption,
    required this.correctAnswer,
  });

  final String pairId;
  final String selectedOption;
  final String correctAnswer;

  bool get isCorrect => selectedOption == correctAnswer;
}

/// Summary of a completed practice quiz session.
class QuizResult {
  const QuizResult({
    required this.id,
    required this.activityType,
    required this.totalQuestions,
    required this.correctCount,
    required this.completedAtIso,
    required this.missedPairIds,
  });

  final String id;
  final PracticeActivityType activityType;
  final int totalQuestions;
  final int correctCount;
  final String completedAtIso;
  final List<String> missedPairIds;

  double get accuracy =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] as String,
      activityType:
          PracticeActivityType.fromName(json['activityType'] as String?),
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      completedAtIso: json['completedAtIso'] as String? ?? '',
      missedPairIds: (json['missedPairIds'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activityType': activityType.name,
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'completedAtIso': completedAtIso,
      'missedPairIds': missedPairIds,
    };
  }
}
