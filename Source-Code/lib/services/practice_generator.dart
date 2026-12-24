import 'dart:math';

import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/models/quiz_models.dart';

/// Builds structured practice questions from Oppora's offline word pairs.
class PracticeGenerator {
  PracticeGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<PracticeQuestion> generateQuestions({
    required PracticeActivityType activityType,
    required List<OppositePair> pairs,
    int count = 5,
  }) {
    if (pairs.isEmpty) {
      return const [];
    }

    final pool = List<OppositePair>.from(pairs)..shuffle(_random);
    final selected = pool.take(min(count, pool.length)).toList();

    return List.generate(selected.length, (index) {
      final pair = selected[index];
      return switch (activityType) {
        PracticeActivityType.matchOpposite =>
          _buildMatchQuestion(pair, pairs),
        PracticeActivityType.fillInBlank =>
          _buildFillBlankQuestion(pair, pairs),
        PracticeActivityType.multipleChoice =>
          _buildMultipleChoiceQuestion(pair, pairs),
        PracticeActivityType.identifyOpposite =>
          _buildIdentifyQuestion(pair, pairs),
        PracticeActivityType.trueOrFalse =>
          _buildTrueFalseQuestion(pair, pairs, forceTrue: index.isEven),
      };
    });
  }

  PracticeQuestion _buildMatchQuestion(
    OppositePair pair,
    List<OppositePair> allPairs,
  ) {
    final options = _buildOptions(pair, pair.opposite, allPairs);
    return PracticeQuestion(
      activityType: PracticeActivityType.matchOpposite,
      pair: pair,
      instruction: PracticeActivityType.matchOpposite.instruction,
      promptText: 'Match the word below with its opposite.',
      highlightWord: pair.word,
      secondaryLabel: pair.partOfSpeech,
      options: options,
      correctAnswer: pair.opposite,
      explanation: '"${pair.word}" is the opposite of "${pair.opposite}".',
    );
  }

  PracticeQuestion _buildFillBlankQuestion(
    OppositePair pair,
    List<OppositePair> allPairs,
  ) {
    final options = _buildOptions(pair, pair.opposite, allPairs);
    final blanked = _maskWord(pair.exampleOpposite, pair.opposite);
    return PracticeQuestion(
      activityType: PracticeActivityType.fillInBlank,
      pair: pair,
      instruction: PracticeActivityType.fillInBlank.instruction,
      promptText: blanked,
      highlightWord: 'Opposite of "${pair.word}"',
      options: options,
      correctAnswer: pair.opposite,
      explanation:
          'Completed sentence: "${pair.exampleOpposite}" (${pair.word} ↔ ${pair.opposite}).',
    );
  }

  PracticeQuestion _buildMultipleChoiceQuestion(
    OppositePair pair,
    List<OppositePair> allPairs,
  ) {
    final options = _buildOptions(pair, pair.opposite, allPairs);
    return PracticeQuestion(
      activityType: PracticeActivityType.multipleChoice,
      pair: pair,
      instruction: PracticeActivityType.multipleChoice.instruction,
      promptText: 'What is the opposite of "${pair.word}"?',
      highlightWord: pair.word,
      secondaryLabel: pair.wordMeaning,
      options: options,
      correctAnswer: pair.opposite,
      explanation:
          '"${pair.opposite}" means the opposite of "${pair.word}".',
    );
  }

  PracticeQuestion _buildIdentifyQuestion(
    OppositePair pair,
    List<OppositePair> allPairs,
  ) {
    final askForOriginal = _random.nextBool();
    final promptWord = askForOriginal ? pair.opposite : pair.word;
    final answer = askForOriginal ? pair.word : pair.opposite;
    final options = _buildOptions(pair, answer, allPairs);

    return PracticeQuestion(
      activityType: PracticeActivityType.identifyOpposite,
      pair: pair,
      instruction: PracticeActivityType.identifyOpposite.instruction,
      promptText: 'Find the opposite word for:',
      highlightWord: promptWord,
      secondaryLabel: '${pair.partOfSpeech} • ${pair.difficulty.label}',
      options: options,
      correctAnswer: answer,
      explanation:
          'The opposite of "$promptWord" is "$answer".',
    );
  }

  PracticeQuestion _buildTrueFalseQuestion(
    OppositePair pair,
    List<OppositePair> allPairs, {
    required bool forceTrue,
  }) {
    final otherCandidates =
        allPairs.where((item) => item.id != pair.id).toList();
    final isTruePair = forceTrue || otherCandidates.isEmpty;

    final shownOpposite = isTruePair
        ? pair.opposite
        : otherCandidates[_random.nextInt(otherCandidates.length)].opposite;

    final correct = isTruePair ? 'True' : 'False';
    final explanation = isTruePair
        ? 'Yes! "${pair.word}" and "${pair.opposite}" are true opposites.'
        : 'Not quite. The opposite of "${pair.word}" is "${pair.opposite}", not "$shownOpposite".';

    return PracticeQuestion(
      activityType: PracticeActivityType.trueOrFalse,
      pair: pair,
      instruction: PracticeActivityType.trueOrFalse.instruction,
      promptText: 'Are these two words opposites?',
      highlightWord: '${pair.word}  ↔  $shownOpposite',
      options: const ['True', 'False'],
      correctAnswer: correct,
      explanation: explanation,
    );
  }

  List<String> _buildOptions(
    OppositePair target,
    String correctAnswer,
    List<OppositePair> allPairs,
  ) {
    final seen = <String>{
      correctAnswer.toLowerCase(),
      target.word.toLowerCase(),
      target.opposite.toLowerCase(),
    };
    final options = <String>[correctAnswer];

    final sameCategory = allPairs
        .where((p) => p.id != target.id && p.categoryId == target.categoryId)
        .toList()
      ..shuffle(_random);
    final others = allPairs
        .where((p) => p.id != target.id && p.categoryId != target.categoryId)
        .toList()
      ..shuffle(_random);

    for (final candidate in [...sameCategory, ...others]) {
      if (options.length >= 4) {
        break;
      }
      final word = candidate.opposite;
      if (seen.add(word.toLowerCase())) {
        options.add(word);
      }
      if (options.length < 4 && seen.add(candidate.word.toLowerCase())) {
        options.add(candidate.word);
      }
    }

    options.shuffle(_random);
    return options;
  }

  String _maskWord(String sentence, String target) {
    if (sentence.trim().isEmpty) {
      return 'The opposite of a word can complete this blank: ____';
    }
    final pattern = RegExp(RegExp.escape(target), caseSensitive: false);
    if (pattern.hasMatch(sentence)) {
      return sentence.replaceFirst(pattern, '______');
    }
    return '$sentence (Opposite: ______)';
  }
}
