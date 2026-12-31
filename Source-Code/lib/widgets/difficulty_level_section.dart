import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../screens/vocabulary_search_screen.dart';
import '../services/bookmark_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'lexivo_card.dart';

/// Reusable difficulty-based learning section for Beginner, Intermediate, and Advanced levels.
class DifficultyLevelSection extends StatelessWidget {
  const DifficultyLevelSection({
    super.key,
    this.words = WordEntry.sampleLibrary,
    this.bookmarkService,
  });

  final List<WordEntry> words;
  final BookmarkService? bookmarkService;

  int _countFor(WordDifficulty difficulty) {
    return words.where((w) => w.difficulty == difficulty).length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final levels = <_LevelMeta>[
      _LevelMeta(
        difficulty: WordDifficulty.beginner,
        title: 'Beginner',
        subtitle: 'Simple everyday words to build a strong foundation.',
        color: AppColors.success,
        bars: 1,
        count: _countFor(WordDifficulty.beginner),
      ),
      _LevelMeta(
        difficulty: WordDifficulty.intermediate,
        title: 'Intermediate',
        subtitle: 'Practical words for clear work and study communication.',
        color: AppColors.warning,
        bars: 2,
        count: _countFor(WordDifficulty.intermediate),
      ),
      _LevelMeta(
        difficulty: WordDifficulty.advanced,
        title: 'Advanced',
        subtitle: 'Expressive vocabulary for persuasive speaking & writing.',
        color: AppColors.error,
        bars: 3,
        count: _countFor(WordDifficulty.advanced),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Learn by Difficulty', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Choose a level that matches your current pace.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        ...levels.map(
          (level) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: LexivoCard(
              key: ValueKey('difficulty-card-${level.difficulty.name}'),
              padding: AppSpacing.cardPaddingCompact,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VocabularySearchScreen(
                      words: words,
                      initialDifficulty: level.difficulty,
                      bookmarkService: bookmarkService,
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: level.color.withValues(alpha: 0.12),
                      borderRadius: AppSpacing.borderMd,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(3, (index) {
                        final filled = index < level.bars;
                        return Container(
                          width: 6,
                          height: 10 + (index * 5),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: filled
                                ? level.color
                                : level.color.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              level.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: level.color,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: level.color.withValues(alpha: 0.12),
                                borderRadius: AppSpacing.borderPill,
                              ),
                              child: Text(
                                '${level.count} words',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: level.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          level.subtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LevelMeta {
  const _LevelMeta({
    required this.difficulty,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.bars,
    required this.count,
  });

  final WordDifficulty difficulty;
  final String title;
  final String subtitle;
  final Color color;
  final int bars;
  final int count;
}
