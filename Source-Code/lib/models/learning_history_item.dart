/// Category of a recorded item in the learner's study history.
enum LearningHistoryType {
  word,
  quiz,
  fillBlanks,
  wordMatch,
  dailyChallenge;

  bool get isWord => this == LearningHistoryType.word;

  static LearningHistoryType fromString(String? value) {
    return LearningHistoryType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => LearningHistoryType.word,
    );
  }
}

/// Represents a previously studied word or completed learning activity.
class LearningHistoryItem {
  const LearningHistoryItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.wordId,
    this.scoreLabel,
  });

  final String id;
  final LearningHistoryType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String? wordId;
  final String? scoreLabel;

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toIso8601String(),
        'wordId': wordId,
        'scoreLabel': scoreLabel,
      };

  factory LearningHistoryItem.fromJson(Map<String, Object?> json) =>
      LearningHistoryItem(
        id: json['id'] as String,
        type: LearningHistoryType.fromString(json['type'] as String?),
        title: (json['title'] as String?) ?? '',
        subtitle: (json['subtitle'] as String?) ?? '',
        timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
            DateTime.now(),
        wordId: json['wordId'] as String?,
        scoreLabel: json['scoreLabel'] as String?,
      );
}
