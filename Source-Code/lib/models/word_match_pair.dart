import 'dart:math';

import 'word_entry.dart';

/// Represents a single word-to-meaning pair in a matching activity round.
class WordMatchPair {
  const WordMatchPair({
    required this.id,
    required this.term,
    required this.meaning,
    required this.difficulty,
  });

  final String id;
  final String term;
  final String meaning;
  final WordDifficulty difficulty;
}

/// Holds the words and shuffled meanings for one word-matching round.
class WordMatchRound {
  const WordMatchRound({
    required this.pairs,
    required this.shuffledMeanings,
  });

  final List<WordMatchPair> pairs;

  /// Shuffled list of pairs whose [WordMatchPair.meaning] values are shown
  /// in the right column. Matching succeeds when `left.id == right.id`.
  final List<WordMatchPair> shuffledMeanings;

  static WordMatchRound generate({
    List<WordEntry> library = WordEntry.sampleLibrary,
    WordDifficulty? difficulty,
    int maxPairs = 5,
    int? seed,
  }) {
    final random = seed == null ? null : Random(seed);
    final pool = difficulty == null
        ? List<WordEntry>.from(library)
        : library.where((w) => w.difficulty == difficulty).toList();

    if (random != null) {
      pool.shuffle(random);
    }

    final selected = pool.take(maxPairs).toList();
    final pairs = selected
        .map(
          (w) => WordMatchPair(
            id: w.id,
            term: w.term,
            meaning: w.definition,
            difficulty: w.difficulty,
          ),
        )
        .toList();

    final shuffled = List<WordMatchPair>.from(pairs);
    if (random != null) {
      shuffled.shuffle(random);
    } else if (shuffled.length > 1) {
      // Deterministic rotation so meanings never start aligned with words.
      final first = shuffled.removeAt(0);
      shuffled.add(first);
    }

    return WordMatchRound(pairs: pairs, shuffledMeanings: shuffled);
  }
}
