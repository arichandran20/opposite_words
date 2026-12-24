import 'package:oppora/models/opposite_pair.dart';

/// Deterministic, calendar-day selector for Oppora's Daily Word feature.
class DailyWordService {
  const DailyWordService();

  static final DateTime _anchorUtc = DateTime.utc(2026, 1, 1);

  /// Formats a local calendar date as `YYYY-MM-DD`.
  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Resolves the Daily Word for [date], reusing the stored pair if it was
  /// already selected for the same calendar day.
  ({OppositePair pair, String dateKey, bool changed})? resolveDailyWord({
    required List<OppositePair> pairs,
    required DateTime date,
    required String lastStoredDate,
    required String lastStoredPairId,
  }) {
    if (pairs.isEmpty) {
      return null;
    }

    final todayKey = dateKey(date);

    if (lastStoredDate == todayKey && lastStoredPairId.isNotEmpty) {
      for (final pair in pairs) {
        if (pair.id == lastStoredPairId) {
          return (pair: pair, dateKey: todayKey, changed: false);
        }
      }
    }

    final dayUtc = DateTime.utc(date.year, date.month, date.day);
    final dayOffset = dayUtc.difference(_anchorUtc).inDays;
    var index = ((dayOffset % pairs.length) + pairs.length) % pairs.length;

    // Ensure the next calendar day picks a different word when possible.
    if (pairs.length >= 2 &&
        lastStoredDate.isNotEmpty &&
        lastStoredDate != todayKey &&
        pairs[index].id == lastStoredPairId) {
      index = (index + 1) % pairs.length;
    }

    return (
      pair: pairs[index],
      dateKey: todayKey,
      changed: true,
    );
  }
}
