import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/bookmark_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import 'word_detail_screen.dart';

/// Daily vocabulary challenge screen featuring new words, examples, and completion tracking.
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({
    super.key,
    required this.challengeService,
    this.bookmarkService,
  });

  final DailyChallengeService challengeService;
  final BookmarkService? bookmarkService;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  final PronunciationService _pronunciationService = PronunciationService();

  @override
  void dispose() {
    _pronunciationService.dispose();
    super.dispose();
  }

  Color _difficultyColor(WordDifficulty difficulty) {
    return switch (difficulty) {
      WordDifficulty.beginner => AppColors.success,
      WordDifficulty.intermediate => AppColors.warning,
      WordDifficulty.advanced => AppColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Challenge')),
      body: ListenableBuilder(
        listenable: widget.challengeService,
        builder: (context, _) {
          final service = widget.challengeService;
          final words = service.dailyWords;
          final completed = service.completedCount;
          final total = service.totalCount;

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Progress Hero Card
              LexivoCard(
                variant: LexivoCardVariant.hero,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TODAY • ${service.todayKey}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.84),
                            letterSpacing: 0.8,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: AppSpacing.borderPill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Text(
                                '${service.streakDays}d streak',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      service.isComplete
                          ? 'Challenge Complete!'
                          : 'Learn $total new words today',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '$completed of $total completed',
                      key: const ValueKey('daily-challenge-progress-text'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: AppSpacing.borderPill,
                      child: LinearProgressIndicator(
                        value: service.progress,
                        minHeight: 7,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              Text("Today's Words", style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),

              ...words.map((word) {
                final isDone = service.isWordCompleted(word.id);
                final diffColor = _difficultyColor(word.difficulty);
                final example = word.displayExamples.isNotEmpty
                    ? word.displayExamples.first
                    : null;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: LexivoCard(
                    key: ValueKey('daily-word-card-${word.id}'),
                    padding: AppSpacing.cardPaddingCompact,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WordDetailScreen(
                            word: word,
                            bookmarkService: widget.bookmarkService,
                            pronunciationService: _pronunciationService,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                word.term,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  decoration: isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: isDone ? AppColors.success : null,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: diffColor.withValues(alpha: 0.12),
                                borderRadius: AppSpacing.borderPill,
                              ),
                              child: Text(
                                word.difficulty.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: diffColor,
                                ),
                              ),
                            ),
                            ListenableBuilder(
                              listenable: _pronunciationService,
                              builder: (context, _) {
                                final isPlaying = _pronunciationService
                                    .isPlayingWord(word.id);
                                return IconButton(
                                  tooltip: isPlaying
                                      ? 'Pause pronunciation'
                                      : 'Play pronunciation',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      _pronunciationService.toggle(word),
                                  icon: Icon(
                                    isPlaying
                                        ? Icons.pause_circle_outline_rounded
                                        : Icons.play_circle_outline_rounded,
                                    color: isPlaying ? AppColors.primary : null,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        if (word.phonetic.isNotEmpty)
                          Text(
                            '${word.phonetic}  •  ${word.partOfSpeech}  •  ${word.category}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(word.definition, style: theme.textTheme.bodyMedium),
                        if (example != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.08),
                              borderRadius: AppSpacing.borderMd,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '"${example.sentence}"',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  example.explanation,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: LexivoButton(
                                key: ValueKey('daily-word-toggle-${word.id}'),
                                label: isDone ? 'Completed' : 'Mark learned',
                                icon: isDone
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                variant: isDone
                                    ? LexivoButtonVariant.tonal
                                    : LexivoButtonVariant.primary,
                                onPressed: () => service.toggleWord(word.id),
                              ),
                            ),
                            if (widget.bookmarkService != null) ...[
                              const SizedBox(width: AppSpacing.xs),
                              ListenableBuilder(
                                listenable: widget.bookmarkService!,
                                builder: (context, _) {
                                  final saved = widget.bookmarkService!
                                      .isBookmarked(word.id);
                                  return IconButton(
                                    tooltip: saved
                                        ? 'Remove from saved'
                                        : 'Save word',
                                    onPressed: () =>
                                        widget.bookmarkService!.toggle(word.id),
                                    icon: Icon(
                                      saved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      color: saved ? AppColors.primary : null,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),

              if (completed > 0)
                LexivoButton(
                  label: 'Reset today',
                  icon: Icons.refresh_rounded,
                  variant: LexivoButtonVariant.ghost,
                  onPressed: service.resetToday,
                ),
            ],
          );
        },
      ),
    );
  }
}
