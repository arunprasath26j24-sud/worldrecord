import 'package:material_ui/material_ui.dart';

import '../models/learning_history_item.dart';
import '../models/word_entry.dart';
import '../services/bookmark_service.dart';
import '../services/history_service.dart';
import '../services/progress_service.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/flashcard_widget.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import 'fill_blank_screen.dart';
import 'quiz_screen.dart';
import 'word_match_screen.dart';

/// Interactive flashcard practice screen with 3D flip animations and deck progress.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    this.words = WordEntry.sampleLibrary,
    this.bookmarkService,
    this.progressService,
    this.historyService,
  });

  final List<WordEntry> words;
  final BookmarkService? bookmarkService;
  final ProgressService? progressService;
  final HistoryService? historyService;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final PronunciationService _pronunciationService = PronunciationService();
  WordDifficulty? _selectedDifficulty;
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _masteredCount = 0;
  int _reviewCount = 0;

  @override
  void dispose() {
    _pronunciationService.dispose();
    super.dispose();
  }

  List<WordEntry> get _deck {
    if (_selectedDifficulty == null) return widget.words;
    return widget.words
        .where((word) => word.difficulty == _selectedDifficulty)
        .toList();
  }

  void _selectDifficulty(WordDifficulty? difficulty) {
    _pronunciationService.stop();
    setState(() {
      _selectedDifficulty = difficulty;
      _currentIndex = 0;
      _isFlipped = false;
      _masteredCount = 0;
      _reviewCount = 0;
    });
  }

  void _flipCard() {
    setState(() => _isFlipped = !_isFlipped);
  }

  void _previousCard() {
    if (_currentIndex <= 0) return;
    _pronunciationService.stop();
    setState(() {
      _currentIndex--;
      _isFlipped = false;
    });
  }

  void _nextCard(int deckLength) {
    if (_currentIndex >= deckLength - 1) return;
    _pronunciationService.stop();
    setState(() {
      _currentIndex++;
      _isFlipped = false;
    });
  }

  void _markCard({required bool gotIt, required int deckLength}) {
    _pronunciationService.stop();
    setState(() {
      if (gotIt) {
        _masteredCount++;
      } else {
        _reviewCount++;
      }
      if (_currentIndex < deckLength - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
      _isFlipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deck = _deck;

    return Scaffold(
      appBar: AppBar(title: const Text('Practice')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Practice activity launchers
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ActionChip(
                  key: const ValueKey('practice-open-quiz-button'),
                  avatar: const Icon(Icons.quiz_outlined, size: 18),
                  label: const Text('Quiz'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(
                          words: widget.words,
                          initialDifficulty: _selectedDifficulty,
                          onQuizCompleted: (widget.progressService == null &&
                                  widget.historyService == null)
                              ? null
                              : (correct, total) {
                                  widget.progressService?.recordQuizResult(
                                    correct: correct,
                                    total: total,
                                  );
                                  widget.historyService?.recordActivity(
                                    type: LearningHistoryType.quiz,
                                    title: 'Vocabulary Quiz',
                                    subtitle:
                                        '$correct of $total correct answers',
                                    scoreLabel: '$correct/$total',
                                  );
                                },
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                ActionChip(
                  key: const ValueKey('practice-open-blanks-button'),
                  avatar: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Fill in Blanks'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FillBlankScreen(
                          words: widget.words,
                          initialDifficulty: _selectedDifficulty,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                ActionChip(
                  key: const ValueKey('practice-open-match-button'),
                  avatar: const Icon(Icons.extension_outlined, size: 18),
                  label: const Text('Word Match'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WordMatchScreen(
                          words: widget.words,
                          initialDifficulty: _selectedDifficulty,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Difficulty filter chips
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _selectedDifficulty == null,
                onSelected: (_) => _selectDifficulty(null),
              ),
              ...WordDifficulty.values.map(
                (level) => ChoiceChip(
                  label: Text(level.label),
                  selected: _selectedDifficulty == level,
                  onSelected: (_) => _selectDifficulty(level),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          if (deck.isEmpty)
            const LexivoCard(
              variant: LexivoCardVariant.filled,
              child: Text('No flashcards available for this level.'),
            )
          else ...[
            // Progress & score header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Card ${_currentIndex + 1} of ${deck.length}',
                  style: theme.textTheme.labelLarge,
                ),
                Row(
                  children: [
                    _scorePill(
                      context,
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.success,
                      value: '$_masteredCount',
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _scorePill(
                      context,
                      icon: Icons.refresh_rounded,
                      color: AppColors.warning,
                      value: '$_reviewCount',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: AppSpacing.borderPill,
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / deck.length,
                minHeight: 6,
                backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Interactive 3D Flashcard
            FlashcardWidget(
              word: deck[_currentIndex],
              isFlipped: _isFlipped,
              onFlip: _flipCard,
            ),

            const SizedBox(height: AppSpacing.md),

            // Audio & Bookmark quick actions for current card
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ListenableBuilder(
                  listenable: _pronunciationService,
                  builder: (context, _) {
                    final word = deck[_currentIndex];
                    final isPlaying = _pronunciationService.isPlayingWord(word.id);
                    return TextButton.icon(
                      onPressed: () => _pronunciationService.toggle(word),
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_outline_rounded
                            : Icons.play_circle_outline_rounded,
                      ),
                      label: Text(isPlaying ? 'Pause' : 'Listen'),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton.icon(
                  key: const ValueKey('flashcard-flip-button'),
                  onPressed: _flipCard,
                  icon: const Icon(Icons.flip_rounded),
                  label: Text(_isFlipped ? 'Show word' : 'Flip card'),
                ),
                if (widget.bookmarkService != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ListenableBuilder(
                    listenable: widget.bookmarkService!,
                    builder: (context, _) {
                      final word = deck[_currentIndex];
                      final saved = widget.bookmarkService!.isBookmarked(word.id);
                      return TextButton.icon(
                        onPressed: () => widget.bookmarkService!.toggle(word.id),
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                        ),
                        label: Text(saved ? 'Saved' : 'Save'),
                      );
                    },
                  ),
                ],
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Self-rating buttons
            Row(
              children: [
                Expanded(
                  child: LexivoButton(
                    key: const ValueKey('flashcard-review-button'),
                    label: 'Still learning',
                    icon: Icons.replay_rounded,
                    variant: LexivoButtonVariant.secondary,
                    onPressed: () => _markCard(gotIt: false, deckLength: deck.length),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: LexivoButton(
                    key: const ValueKey('flashcard-got-it-button'),
                    label: 'Got it',
                    icon: Icons.check_rounded,
                    onPressed: () => _markCard(gotIt: true, deckLength: deck.length),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            // Previous / Next deck navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  key: const ValueKey('flashcard-prev-button'),
                  onPressed: _currentIndex > 0 ? _previousCard : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('Previous'),
                ),
                TextButton.icon(
                  key: const ValueKey('flashcard-next-button'),
                  onPressed: _currentIndex < deck.length - 1
                      ? () => _nextCard(deck.length)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('Next'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _scorePill(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppSpacing.borderPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            value,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
