import 'dart:math';

import 'word_entry.dart';

/// Represents a single fill-in-the-blank sentence question.
class FillBlankQuestion {
  const FillBlankQuestion({
    required this.word,
    required this.sentenceWithBlank,
    required this.fullSentence,
    required this.explanation,
    required this.options,
    required this.correctIndex,
  });

  final WordEntry word;
  final String sentenceWithBlank;
  final String fullSentence;
  final String explanation;
  final List<String> options;
  final int correctIndex;

  String get correctWord => options[correctIndex];

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  /// Generates 4-option fill-in-the-blank questions from [library].
  static List<FillBlankQuestion> generate({
    List<WordEntry> library = WordEntry.sampleLibrary,
    WordDifficulty? difficulty,
    int? seed,
  }) {
    final random = seed == null ? null : Random(seed);
    final pool = difficulty == null
        ? List<WordEntry>.from(library)
        : library.where((w) => w.difficulty == difficulty).toList();

    if (random != null) {
      pool.shuffle(random);
    }

    final questions = <FillBlankQuestion>[];
    for (var i = 0; i < pool.length; i++) {
      final target = pool[i];
      final examples = target.displayExamples;
      if (examples.isEmpty) continue;

      final pattern = RegExp(RegExp.escape(target.term), caseSensitive: false);
      final chosen = examples.firstWhere(
        (ex) => pattern.hasMatch(ex.sentence),
        orElse: () => examples.first,
      );

      final blanked = pattern.hasMatch(chosen.sentence)
          ? chosen.sentence.replaceFirst(pattern, '______')
          : 'Choose the word that means: ${target.definition}';

      final candidates = library.where((w) => w.id != target.id).toList();
      if (random != null) {
        candidates.shuffle(random);
      } else {
        final shift = (i * 2 + 1) % (candidates.isEmpty ? 1 : candidates.length);
        final rotated = [
          ...candidates.sublist(shift),
          ...candidates.sublist(0, shift),
        ];
        candidates
          ..clear()
          ..addAll(rotated);
      }

      final distractors = <String>[];
      for (final candidate in candidates) {
        if (candidate.term.toLowerCase() != target.term.toLowerCase() &&
            !distractors.contains(candidate.term)) {
          distractors.add(candidate.term);
        }
        if (distractors.length == 3) break;
      }

      if (distractors.length < 3) continue;

      final options = <String>[...distractors];
      final insertIndex = random != null ? random.nextInt(4) : (i + 2) % 4;
      options.insert(insertIndex, target.term);

      questions.add(
        FillBlankQuestion(
          word: target,
          sentenceWithBlank: blanked,
          fullSentence: chosen.sentence,
          explanation: chosen.explanation,
          options: options,
          correctIndex: insertIndex,
        ),
      );
    }

    return questions;
  }
}
