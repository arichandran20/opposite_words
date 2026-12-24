import 'package:oppora/models/opposite_pair.dart';

/// Practice activities supported by Oppora.
enum PracticeActivityType {
  multipleChoice,
  matchPairs,
  fillInBlank,
  timedDrill,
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
      activityType: PracticeActivityType.values.firstWhere(
        (type) => type.name == json['activityType'],
        orElse: () => PracticeActivityType.multipleChoice,
      ),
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
