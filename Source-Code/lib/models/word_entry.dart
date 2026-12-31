/// Represents a single vocabulary entry stored in Lexivo.
class WordEntry {
  const WordEntry({
    required this.id,
    required this.term,
    required this.definition,
    this.example = '',
    this.isFavorite = false,
  });

  final String id;
  final String term;
  final String definition;
  final String example;
  final bool isFavorite;

  WordEntry copyWith({
    String? id,
    String? term,
    String? definition,
    String? example,
    bool? isFavorite,
  }) {
    return WordEntry(
      id: id ?? this.id,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      example: example ?? this.example,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'term': term,
        'definition': definition,
        'example': example,
        'isFavorite': isFavorite,
      };

  factory WordEntry.fromJson(Map<String, Object?> json) => WordEntry(
        id: json['id'] as String,
        term: json['term'] as String,
        definition: json['definition'] as String,
        example: (json['example'] as String?) ?? '',
        isFavorite: (json['isFavorite'] as bool?) ?? false,
      );
}
