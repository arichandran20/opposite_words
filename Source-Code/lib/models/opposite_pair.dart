/// Difficulty level for an opposite-word pair.
enum WordDifficulty {
  beginner,
  intermediate,
  advanced;

  String get label => switch (this) {
        WordDifficulty.beginner => 'Beginner',
        WordDifficulty.intermediate => 'Intermediate',
        WordDifficulty.advanced => 'Advanced',
      };

  static WordDifficulty fromString(String value) {
    return WordDifficulty.values.firstWhere(
      (level) => level.name == value.toLowerCase(),
      orElse: () => WordDifficulty.beginner,
    );
  }
}

/// Core data model representing a word and its opposite with examples and guidance.
class OppositePair {
  const OppositePair({
    required this.id,
    required this.word,
    required this.opposite,
    required this.categoryId,
    required this.partOfSpeech,
    required this.difficulty,
    required this.exampleWord,
    required this.exampleOpposite,
    required this.usageTip,
  });

  final String id;
  final String word;
  final String opposite;
  final String categoryId;
  final String partOfSpeech;
  final WordDifficulty difficulty;
  final String exampleWord;
  final String exampleOpposite;
  final String usageTip;

  factory OppositePair.fromJson(Map<String, dynamic> json) {
    return OppositePair(
      id: json['id'] as String,
      word: json['word'] as String,
      opposite: json['opposite'] as String,
      categoryId: json['categoryId'] as String,
      partOfSpeech: json['partOfSpeech'] as String? ?? 'adjective',
      difficulty: WordDifficulty.fromString(
        json['difficulty'] as String? ?? 'beginner',
      ),
      exampleWord: json['exampleWord'] as String? ?? '',
      exampleOpposite: json['exampleOpposite'] as String? ?? '',
      usageTip: json['usageTip'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'opposite': opposite,
      'categoryId': categoryId,
      'partOfSpeech': partOfSpeech,
      'difficulty': difficulty.name,
      'exampleWord': exampleWord,
      'exampleOpposite': exampleOpposite,
      'usageTip': usageTip,
    };
  }
}
