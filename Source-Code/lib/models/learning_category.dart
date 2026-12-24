/// Represents a thematic group of opposite words for structured learning.
class LearningCategory {
  const LearningCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String description;
  final String iconKey;
}
