import 'dart:math';

import 'package:oppora/models/opposite_pair.dart';

/// Single tile shown on the Match the Opposite board.
class MatchCardItem {
  const MatchCardItem({
    required this.pairId,
    required this.label,
  });

  final String pairId;
  final String label;
}

/// Outcome of attempting to match a selected word and opposite tile.
enum MatchAttemptResult {
  waiting,
  matched,
  mismatched,
}

/// Pure, testable game engine managing state and scoring for Match the Opposite.
class MatchingGameSession {
  MatchingGameSession({
    required List<OppositePair> sourcePairs,
    this.pairCount = 6,
    Random? random,
  })  : _sourcePairs = List<OppositePair>.from(sourcePairs),
        _random = random ?? Random() {
    reset();
  }

  final List<OppositePair> _sourcePairs;
  final int pairCount;
  final Random _random;

  List<OppositePair> activePairs = const [];
  List<MatchCardItem> wordCards = const [];
  List<MatchCardItem> oppositeCards = const [];

  String? selectedWordPairId;
  String? selectedOppositePairId;
  Set<String> matchedPairIds = {};
  int mistakes = 0;

  String? mismatchedWordPairId;
  String? mismatchedOppositePairId;

  bool get isComplete =>
      activePairs.isNotEmpty && matchedPairIds.length == activePairs.length;

  int get completedCount => matchedPairIds.length;
  int get totalPairs => activePairs.length;

  void reset() {
    final pool = List<OppositePair>.from(_sourcePairs)..shuffle(_random);
    activePairs = pool.take(min(pairCount, pool.length)).toList();

    wordCards = activePairs
        .map((pair) => MatchCardItem(pairId: pair.id, label: pair.word))
        .toList()
      ..shuffle(_random);

    oppositeCards = activePairs
        .map((pair) => MatchCardItem(pairId: pair.id, label: pair.opposite))
        .toList()
      ..shuffle(_random);

    selectedWordPairId = null;
    selectedOppositePairId = null;
    matchedPairIds = {};
    mistakes = 0;
    mismatchedWordPairId = null;
    mismatchedOppositePairId = null;
  }

  MatchAttemptResult selectWord(String pairId) {
    if (matchedPairIds.contains(pairId) || isComplete) {
      return MatchAttemptResult.waiting;
    }
    clearMismatch();
    selectedWordPairId = selectedWordPairId == pairId ? null : pairId;
    return _evaluateIfReady();
  }

  MatchAttemptResult selectOpposite(String pairId) {
    if (matchedPairIds.contains(pairId) || isComplete) {
      return MatchAttemptResult.waiting;
    }
    clearMismatch();
    selectedOppositePairId = selectedOppositePairId == pairId ? null : pairId;
    return _evaluateIfReady();
  }

  void clearMismatch() {
    mismatchedWordPairId = null;
    mismatchedOppositePairId = null;
  }

  MatchAttemptResult _evaluateIfReady() {
    final wordId = selectedWordPairId;
    final oppositeId = selectedOppositePairId;
    if (wordId == null || oppositeId == null) {
      return MatchAttemptResult.waiting;
    }

    selectedWordPairId = null;
    selectedOppositePairId = null;

    if (wordId == oppositeId) {
      matchedPairIds = Set<String>.from(matchedPairIds)..add(wordId);
      return MatchAttemptResult.matched;
    }

    mistakes++;
    mismatchedWordPairId = wordId;
    mismatchedOppositePairId = oppositeId;
    return MatchAttemptResult.mismatched;
  }

  /// Calculates score using matched pairs, mistake penalty, and a small speed bonus.
  int calculateScore({required int elapsedSeconds}) {
    final base = matchedPairIds.length * 100;
    final penalty = mistakes * 15;
    final speedBonus = isComplete ? max(0, 60 - elapsedSeconds) : 0;
    return max(0, base - penalty + speedBonus);
  }
}
