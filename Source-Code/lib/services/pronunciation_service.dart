/// Provides pronunciation guidance for words and opposites.
///
/// Uses offline phonetic guides by default so the app works without extra
/// native plugins; a TTS-backed implementation can be swapped in later.
class PronunciationService {
  const PronunciationService();

  String formatGuide(String word, String phonetic) {
    final trimmed = phonetic.trim();
    if (trimmed.isEmpty) {
      return 'Pronounce: $word';
    }
    return '$word  •  $trimmed';
  }
}
