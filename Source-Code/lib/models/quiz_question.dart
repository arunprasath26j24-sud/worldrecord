import 'dart:math';

import 'word_entry.dart';

/// Represents a single 4-option multiple-choice vocabulary quiz question.
class QuizQuestion {
  const QuizQuestion({
    required this.word,
    required this.options,
    required this.correctIndex,
  });

  final WordEntry word;
  final List<String> options;
  final int correctIndex;

  String get correctOption => options[correctIndex];

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  /// Generates 4-option multiple-choice questions from [library].
  ///
  /// When [difficulty] is provided, questions are drawn from matching words
  /// while distractors may fall back to the full [library] so every question
  /// always has four distinct options.
  static List<QuizQuestion> generate({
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

    final questions = <QuizQuestion>[];
    for (var i = 0; i < pool.length; i++) {
      final target = pool[i];
      final distractors = <String>[];

      // Pick 3 unique distractor definitions deterministically or shuffled.
      final candidates = library.where((w) => w.id != target.id).toList();
      if (random != null) {
        candidates.shuffle(random);
      } else {
        // Rotate candidates by question index so answers vary naturally.
        final shift = (i * 3) % (candidates.isEmpty ? 1 : candidates.length);
        final rotated = [
          ...candidates.sublist(shift),
          ...candidates.sublist(0, shift),
        ];
        candidates
          ..clear()
          ..addAll(rotated);
      }

      for (final candidate in candidates) {
        if (candidate.definition != target.definition &&
            !distractors.contains(candidate.definition)) {
          distractors.add(candidate.definition);
        }
        if (distractors.length == 3) break;
      }

      if (distractors.length < 3) continue;

      final options = <String>[...distractors];
      final insertIndex = random != null
          ? random.nextInt(4)
          : (i + 1) % 4;
      options.insert(insertIndex, target.definition);

      questions.add(
        QuizQuestion(
          word: target,
          options: options,
          correctIndex: insertIndex,
        ),
      );
    }

    return questions;
  }
}
