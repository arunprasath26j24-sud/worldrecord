/// A beginner-friendly example sentence paired with a plain-language explanation.
class ExampleSentence {
  const ExampleSentence({
    required this.sentence,
    required this.explanation,
  });

  final String sentence;
  final String explanation;

  Map<String, Object?> toJson() => {
        'sentence': sentence,
        'explanation': explanation,
      };

  factory ExampleSentence.fromJson(Map<String, Object?> json) => ExampleSentence(
        sentence: (json['sentence'] as String?) ?? '',
        explanation: (json['explanation'] as String?) ?? '',
      );
}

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
    this.examples = const [],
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
  final List<ExampleSentence> examples;
  final List<String> synonyms;
  final bool isFavorite;

  /// All available beginner examples, falling back to [example] when needed.
  List<ExampleSentence> get displayExamples {
    if (examples.isNotEmpty) return examples;
    if (example.isNotEmpty) {
      return [
        ExampleSentence(
          sentence: example,
          explanation: 'Shows how "$term" is used naturally in a sentence.',
        ),
      ];
    }
    return const [];
  }

  WordEntry copyWith({
    String? id,
    String? term,
    String? definition,
    String? phonetic,
    String? partOfSpeech,
    String? category,
    WordDifficulty? difficulty,
    String? example,
    List<ExampleSentence>? examples,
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
      examples: examples ?? this.examples,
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
        'examples': examples.map((e) => e.toJson()).toList(),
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
        examples: (json['examples'] as List<dynamic>?)
                ?.map(
                  (e) => ExampleSentence.fromJson(
                    Map<String, Object?>.from(e as Map),
                  ),
                )
                .toList() ??
            const [],
        synonyms: (json['synonyms'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        isFavorite: (json['isFavorite'] as bool?) ?? false,
      );

  /// Curated starter vocabulary library used for search, details, and practice.
  static const List<WordEntry> sampleLibrary = [
    WordEntry(
      id: 'w1',
      term: 'Eloquent',
      phonetic: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      category: 'Communication',
      difficulty: WordDifficulty.advanced,
      definition: 'Fluent, persuasive, and expressive in speaking or writing.',
      example: 'She gave an eloquent speech that inspired the whole room.',
      examples: [
        ExampleSentence(
          sentence: 'She gave an eloquent speech that inspired the whole room.',
          explanation: 'Here, "eloquent" describes speaking clearly and moving people with your words.',
        ),
        ExampleSentence(
          sentence: 'His eloquent thank-you note made everyone smile.',
          explanation: 'You can also use "eloquent" for short writing that feels warm and well expressed.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'He stayed resilient after failing the quiz and tried again.',
          explanation: '"Resilient" means not giving up and bouncing back after a mistake.',
        ),
        ExampleSentence(
          sentence: 'A resilient mindset helps learners stay consistent every day.',
          explanation: 'Use it before a noun like "mindset" or "person" to praise steady strength.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'We took a pragmatic approach to finish the project on time.',
          explanation: 'It means choosing what works best in real life instead of chasing a perfect idea.',
        ),
        ExampleSentence(
          sentence: 'Buying a simple notebook first is a pragmatic choice.',
          explanation: 'Here it describes a smart, useful decision that saves time or money.',
        ),
      ],
      synonyms: ['practical', 'realistic', 'sensible'],
    ),
    WordEntry(
      id: 'w4',
      term: 'Lucid',
      phonetic: '/ˈluː.sɪd/',
      partOfSpeech: 'adjective',
      category: 'Explanation',
      difficulty: WordDifficulty.intermediate,
      definition: 'Expressed clearly and easy to understand.',
      example: 'Her lucid explanation made the grammar rule click immediately.',
      examples: [
        ExampleSentence(
          sentence: 'Her lucid explanation made the grammar rule easy to follow.',
          explanation: '"Lucid" means very clear, so the listener understands right away.',
        ),
        ExampleSentence(
          sentence: 'The guide gave lucid steps for setting up the app.',
          explanation: 'Use it for instructions, notes, or answers that are simple and uncluttered.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'Our trip itinerary shows the train time and hotel address.',
          explanation: 'An "itinerary" is simply your travel checklist of times and places.',
        ),
        ExampleSentence(
          sentence: 'I added a park visit to our Sunday itinerary.',
          explanation: 'You can add or remove stops from your itinerary just like a daily schedule.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'Good synergy in our study group helped everyone pass.',
          explanation: '"Synergy" describes teamwork where working together gives better results than working alone.',
        ),
        ExampleSentence(
          sentence: 'The two teams showed great synergy during the event.',
          explanation: 'Use it when people cooperate smoothly and support each other.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'Meeting my old friend at the cafe was pure serendipity.',
          explanation: '"Serendipity" means a happy surprise you did not plan for.',
        ),
        ExampleSentence(
          sentence: 'Discovering that quiet bookshop was serendipity.',
          explanation: 'Use it when you stumble onto something good by luck.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'Low latency makes the video call feel instant.',
          explanation: '"Latency" is the tiny pause between sending something and seeing a response.',
        ),
        ExampleSentence(
          sentence: 'Saving words on the phone keeps search latency very low.',
          explanation: 'In apps, lower latency means faster, smoother interactions.',
        ),
      ],
      synonyms: ['delay', 'lag', 'wait'],
    ),
    WordEntry(
      id: 'w9',
      term: 'Break the ice',
      phonetic: '/breɪk ði aɪs/',
      partOfSpeech: 'idiom',
      category: 'Communication',
      difficulty: WordDifficulty.beginner,
      definition: 'To do or say something that makes people feel relaxed and talkative.',
      example: 'A quick word game helped break the ice in class.',
      examples: [
        ExampleSentence(
          sentence: 'A quick word game helped break the ice in class.',
          explanation: 'This idiom has nothing to do with real ice — it means helping shy strangers start talking.',
        ),
        ExampleSentence(
          sentence: 'He told a friendly joke to break the ice at the meeting.',
          explanation: 'Use it when someone starts a conversation in a warm, comfortable way.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'A scalable app keeps working well even with thousands of users.',
          explanation: '"Scalable" means able to grow bigger without breaking or slowing down.',
        ),
        ExampleSentence(
          sentence: 'We need a scalable plan for our growing word list.',
          explanation: 'Use it for systems, plans, or businesses built to expand easily.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'Keep your email concise so it is easy to read quickly.',
          explanation: '"Concise" means short and clear — no extra, unnecessary words.',
        ),
        ExampleSentence(
          sentence: 'Write concise definitions so flashcards are easy to scan.',
          explanation: 'Short study notes are a great example of concise writing.',
        ),
      ],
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
      examples: [
        ExampleSentence(
          sentence: 'Looking at mountain photos gave me strong wanderlust.',
          explanation: '"Wanderlust" is the excited feeling of wanting to go on a trip and see new places.',
        ),
        ExampleSentence(
          sentence: 'Learning new phrases fuels her wanderlust for Japan.',
          explanation: 'Use it to talk about loving adventure and exploring different countries.',
        ),
      ],
      synonyms: ['curiosity', 'restlessness', 'travel bug'],
    ),
  ];
}
