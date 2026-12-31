import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/bookmark_service.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import 'word_detail_screen.dart';

/// Saved screen showing bookmarked and favorite vocabulary words.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.bookmarkService,
    this.words = WordEntry.sampleLibrary,
    this.onExplore,
  });

  final BookmarkService bookmarkService;
  final List<WordEntry> words;
  final VoidCallback? onExplore;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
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

  Future<void> _removeBookmark(WordEntry word) async {
    await widget.bookmarkService.remove(word.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${word.term}" from saved'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.bookmarkService.save(word.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: ListenableBuilder(
        listenable: widget.bookmarkService,
        builder: (context, _) {
          final saved = widget.bookmarkService.savedWords(widget.words);

          if (saved.isEmpty) {
            return Center(
              child: Padding(
                padding: AppSpacing.screenPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const EmptyStateCard(
                      icon: Icons.bookmark_border_rounded,
                      title: 'No saved words yet',
                      subtitle:
                          'Bookmark words while exploring or searching to review them here anytime.',
                    ),
                    if (widget.onExplore != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      LexivoButton(
                        label: 'Explore topics',
                        icon: Icons.explore_outlined,
                        variant: LexivoButtonVariant.tonal,
                        onPressed: widget.onExplore,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              Text(
                '${saved.length} saved ${saved.length == 1 ? 'word' : 'words'}',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ...saved.map((word) {
                final diffColor = _difficultyColor(word.difficulty);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: LexivoCard(
                    key: ValueKey('saved-word-${word.id}'),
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
                                style: theme.textTheme.titleMedium,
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
                            IconButton(
                              key: ValueKey('remove-saved-${word.id}'),
                              tooltip: 'Remove from saved',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _removeBookmark(word),
                              icon: const Icon(
                                Icons.bookmark_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        if (word.phonetic.isNotEmpty)
                          Text(
                            '${word.phonetic}  •  ${word.partOfSpeech}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          word.definition,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
