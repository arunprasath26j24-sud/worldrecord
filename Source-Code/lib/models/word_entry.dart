/// Difficulty tier for a vocabulary entry.
enum WordDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const WordDifficulty(this.label);

  final String label;

  static WordDifficulty fromString(String? value) {
    final normalized = value?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'beginner' => WordDifficulty.beginner,
      'advanced' => WordDifficulty.advanced,
      _ => WordDifficulty.intermediate,
    };
  }
}

/// Represents a single vocabulary entry stored in Lexivo.
class WordEntry {
  const WordEntry({
    required this.id,
    required this.term,
    required this.definition,
    this.phonetic = '',
    this.partOfSpeech = 'word',
    this.category = 'Daily Life',
    this.difficulty = WordDifficulty.intermediate,
    this.example = '',
    this.synonyms = const [],
    this.isFavorite = false,
  });

  final String id;
  final String term;
  final String definition;
  final String phonetic;
  final String partOfSpeech;
  final String category;
  final WordDifficulty difficulty;
  final String example;
  final List<String> synonyms;
  final bool isFavorite;

  WordEntry copyWith({
    String? id,
    String? term,
    String? definition,
    String? phonetic,
    String? partOfSpeech,
    String? category,
    WordDifficulty? difficulty,
    String? example,
    List<String>? synonyms,
    bool? isFavorite,
  }) {
    return WordEntry(
      id: id ?? this.id,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      phonetic: phonetic ?? this.phonetic,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      example: example ?? this.example,
      synonyms: synonyms ?? this.synonyms,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'term': term,
        'definition': definition,
        'phonetic': phonetic,
        'partOfSpeech': partOfSpeech,
        'category': category,
        'difficulty': difficulty.name,
        'example': example,
        'synonyms': synonyms,
        'isFavorite': isFavorite,
      };

  factory WordEntry.fromJson(Map<String, Object?> json) => WordEntry(
        id: json['id'] as String,
        term: json['term'] as String,
        definition: json['definition'] as String,
        phonetic: (json['phonetic'] as String?) ?? '',
        partOfSpeech: (json['partOfSpeech'] as String?) ?? 'word',
        category: (json['category'] as String?) ?? 'Daily Life',
        difficulty: WordDifficulty.fromString(json['difficulty'] as String?),
        example: (json['example'] as String?) ?? '',
        synonyms: (json['synonyms'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        isFavorite: (json['isFavorite'] as bool?) ?? false,
      );

  /// Curated starter vocabulary library used for instant search and discovery.
  static const List<WordEntry> sampleLibrary = [
    WordEntry(
      id: 'w1',
      term: 'Eloquent',
      phonetic: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      category: 'Academic',
      difficulty: WordDifficulty.advanced,
      definition: 'Fluent, persuasive, and expressive in speaking or writing.',
      example: 'She gave an eloquent speech that inspired the whole room.',
      synonyms: ['articulate', 'expressive', 'fluent'],
    ),
    WordEntry(
      id: 'w2',
      term: 'Resilient',
      phonetic: '/rɪˈzɪl.jənt/',
      partOfSpeech: 'adjective',
      category: 'Daily Life',
      difficulty: WordDifficulty.intermediate,
      definition: 'Able to recover quickly from difficulties or setbacks.',
      example: 'A resilient mindset helps learners stay consistent every day.',
      synonyms: ['adaptable', 'strong', 'tough'],
    ),
    WordEntry(
      id: 'w3',
      term: 'Pragmatic',
      phonetic: '/præɡˈmæt.ɪk/',
      partOfSpeech: 'adjective',
      category: 'Business',
      difficulty: WordDifficulty.advanced,
      definition: 'Dealing with things sensibly and realistically based on practical considerations.',
      example: 'We took a pragmatic approach to deliver the release on time.',
      synonyms: ['practical', 'realistic', 'sensible'],
    ),
    WordEntry(
      id: 'w4',
      term: 'Lucid',
      phonetic: '/ˈluː.sɪd/',
      partOfSpeech: 'adjective',
      category: 'Academic',
      difficulty: WordDifficulty.intermediate,
      definition: 'Expressed clearly and easy to understand.',
      example: 'Her lucid explanation made the grammar rule click immediately.',
      synonyms: ['clear', 'coherent', 'intelligible'],
    ),
    WordEntry(
      id: 'w5',
      term: 'Itinerary',
      phonetic: '/aɪˈtɪn.ə.rer.i/',
      partOfSpeech: 'noun',
      category: 'Travel',
      difficulty: WordDifficulty.beginner,
      definition: 'A planned route or schedule of a journey.',
      example: 'Our weekend itinerary includes museums, cafes, and a river walk.',
      synonyms: ['schedule', 'plan', 'route'],
    ),
    WordEntry(
      id: 'w6',
      term: 'Synergy',
      phonetic: '/ˈsɪn.ə.dʒi/',
      partOfSpeech: 'noun',
      category: 'Business',
      difficulty: WordDifficulty.intermediate,
      definition: 'The combined effect of people or teams working together effectively.',
      example: 'Strong synergy between design and engineering sped up the launch.',
      synonyms: ['collaboration', 'teamwork', 'harmony'],
    ),
    WordEntry(
      id: 'w7',
      term: 'Serendipity',
      phonetic: '/ˌser.ənˈdɪp.ɪ.ti/',
      partOfSpeech: 'noun',
      category: 'Daily Life',
      difficulty: WordDifficulty.advanced,
      definition: 'Finding something valuable or pleasant by chance.',
      example: 'Discovering that quiet bookshop was pure serendipity.',
      synonyms: ['fortune', 'luck', 'chance'],
    ),
    WordEntry(
      id: 'w8',
      term: 'Latency',
      phonetic: '/ˈleɪ.tən.si/',
      partOfSpeech: 'noun',
      category: 'Technology',
      difficulty: WordDifficulty.intermediate,
      definition: 'The delay before a transfer of data or response begins.',
      example: 'Caching word lists locally keeps search latency near zero.',
      synonyms: ['delay', 'lag', 'wait'],
    ),
    WordEntry(
      id: 'w9',
      term: 'Break the ice',
      phonetic: '/breɪk ði aɪs/',
      partOfSpeech: 'idiom',
      category: 'Idioms',
      difficulty: WordDifficulty.beginner,
      definition: 'To do or say something that makes people feel relaxed and talkative.',
      example: 'A quick word game helped break the ice in class.',
      synonyms: ['warm up', 'connect', 'ease tension'],
    ),
    WordEntry(
      id: 'w10',
      term: 'Scalable',
      phonetic: '/ˈskeɪ.lə.bəl/',
      partOfSpeech: 'adjective',
      category: 'Technology',
      difficulty: WordDifficulty.beginner,
      definition: 'Capable of growing smoothly to handle more users or data.',
      example: 'They designed a scalable architecture for future language packs.',
      synonyms: ['expandable', 'flexible', 'extensible'],
    ),
    WordEntry(
      id: 'w11',
      term: 'Concise',
      phonetic: '/kənˈsaɪs/',
      partOfSpeech: 'adjective',
      category: 'Business',
      difficulty: WordDifficulty.beginner,
      definition: 'Giving a lot of information clearly and in a few words.',
      example: 'Write concise definitions so flashcards are easy to scan.',
      synonyms: ['brief', 'succinct', 'compact'],
    ),
    WordEntry(
      id: 'w12',
      term: 'Wanderlust',
      phonetic: '/ˈwɒn.də.lʌst/',
      partOfSpeech: 'noun',
      category: 'Travel',
      difficulty: WordDifficulty.intermediate,
      definition: 'A strong desire to travel and explore the world.',
      example: 'Learning new phrases fuels her wanderlust for Japan.',
      synonyms: ['curiosity', 'restlessness', 'travel bug'],
    ),
  ];
}
