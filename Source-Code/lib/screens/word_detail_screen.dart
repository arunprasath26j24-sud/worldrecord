import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/bookmark_service.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import '../widgets/pronunciation_control.dart';

/// Detailed vocabulary view showing meaning, pronunciation, part of speech, and difficulty.
class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.word,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.onPractice,
    this.pronunciationService,
    this.bookmarkService,
  });

  final WordEntry word;
  final bool isFavorite;
  final ValueChanged<bool>? onToggleFavorite;
  final VoidCallback? onPractice;
  final PronunciationService? pronunciationService;
  final BookmarkService? bookmarkService;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late bool _isFavorite = widget.isFavorite;
  late final PronunciationService _pronunciationService =
      widget.pronunciationService ?? PronunciationService();
  late final bool _ownsPronunciationService = widget.pronunciationService == null;

  @override
  void dispose() {
    if (_ownsPronunciationService) {
      _pronunciationService.dispose();
    }
    super.dispose();
  }

  Color _difficultyColor(WordDifficulty difficulty) {
    return switch (difficulty) {
      WordDifficulty.beginner => AppColors.success,
      WordDifficulty.intermediate => AppColors.warning,
      WordDifficulty.advanced => AppColors.error,
    };
  }

  int _difficultyBars(WordDifficulty difficulty) {
    return switch (difficulty) {
      WordDifficulty.beginner => 1,
      WordDifficulty.intermediate => 2,
      WordDifficulty.advanced => 3,
    };
  }

  Future<void> _toggleFavorite() async {
    final service = widget.bookmarkService;
    if (service != null) {
      final saved = await service.toggle(widget.word.id);
      if (!mounted) return;
      setState(() => _isFavorite = saved);
      widget.onToggleFavorite?.call(saved);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved
                  ? 'Saved "${widget.word.term}" to favorites'
                  : 'Removed "${widget.word.term}" from saved',
            ),
          ),
        );
      return;
    }
    setState(() => _isFavorite = !_isFavorite);
    widget.onToggleFavorite?.call(_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final word = widget.word;
    final isSaved = widget.bookmarkService?.isBookmarked(word.id) ?? _isFavorite;
    final diffColor = _difficultyColor(word.difficulty);
    final activeBars = _difficultyBars(word.difficulty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Details'),
        actions: [
          IconButton(
            key: const ValueKey('word-detail-favorite-button'),
            tooltip: isSaved ? 'Remove from saved' : 'Save word',
            onPressed: _toggleFavorite,
            icon: Icon(
              isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isSaved ? AppColors.primary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Hero Header Card: Word + Pronunciation + Listen button
          LexivoCard(
            variant: LexivoCardVariant.hero,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: AppSpacing.borderPill,
                  ),
                  child: Text(
                    word.category.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  word.term,
                  style: theme.textTheme.displaySmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  word.phonetic.isNotEmpty
                      ? word.phonetic
                      : 'Pronunciation unavailable',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PronunciationControl(
                  word: word,
                  service: _pronunciationService,
                  onHeroBackground: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Metadata Row: Part of Speech + Difficulty Level
          Row(
            children: [
              Expanded(
                child: LexivoCard(
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Part of speech', style: theme.textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(
                            Icons.category_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              word.partOfSpeech[0].toUpperCase() +
                                  word.partOfSpeech.substring(1),
                              style: theme.textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: LexivoCard(
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Difficulty level', style: theme.textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          ...List.generate(3, (index) {
                            final filled = index < activeBars;
                            return Container(
                              width: 10,
                              height: 10 + (index * 3),
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: filled
                                    ? diffColor
                                    : diffColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                          const SizedBox(width: AppSpacing.xxs),
                          Expanded(
                            child: Text(
                              word.difficulty.label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: diffColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Meaning Card
          LexivoCard(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.menu_book_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('Meaning', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(word.definition, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),

          // Beginner Examples & Usage Explanations
          if (word.displayExamples.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text('Simple Examples & Usage', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ...word.displayExamples.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: LexivoCard(
                  variant: LexivoCardVariant.filled,
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.14),
                              borderRadius: AppSpacing.borderPill,
                            ),
                            child: Text(
                              '$index',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              '"${item.sentence}"',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Padding(
                        padding: const EdgeInsets.only(left: 32),
                        child: Text(
                          'Usage: ${item.explanation}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],

          // Synonyms Section
          if (word.synonyms.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            LexivoCard(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Synonyms', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: word.synonyms
                        .map((syn) => Chip(label: Text(syn)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),

          // Practice Action
          LexivoButton(
            label: 'Practice this word',
            icon: Icons.style_outlined,
            expand: true,
            onPressed: widget.onPractice ??
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added "${word.term}" to practice queue'),
                    ),
                  );
                },
          ),
        ],
      ),
    );
  }
}
