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

/// Saved words screen allowing users to view, search, filter, and revisit bookmarked words.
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
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  WordDifficulty? _selectedDifficulty;

  @override
  void dispose() {
    _searchController.dispose();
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

  List<WordEntry> _filterSaved(List<WordEntry> saved) {
    final normalized = _query.trim().toLowerCase();
    return saved.where((word) {
      if (_selectedDifficulty != null && word.difficulty != _selectedDifficulty) {
        return false;
      }
      if (normalized.isEmpty) return true;
      return word.term.toLowerCase().contains(normalized) ||
          word.definition.toLowerCase().contains(normalized) ||
          word.category.toLowerCase().contains(normalized) ||
          word.partOfSpeech.toLowerCase().contains(normalized) ||
          word.synonyms.any((s) => s.toLowerCase().contains(normalized));
    }).toList();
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

  void _openWordDetail(WordEntry word) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          word: word,
          bookmarkService: widget.bookmarkService,
          pronunciationService: _pronunciationService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Words')),
      body: ListenableBuilder(
        listenable: widget.bookmarkService,
        builder: (context, _) {
          final allSaved = widget.bookmarkService.savedWords(widget.words);

          if (allSaved.isEmpty) {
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

          final filtered = _filterSaved(allSaved);

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Search within saved words
              TextField(
                key: const ValueKey('saved-search-field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search saved words...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Difficulty filter chips
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedDifficulty == null,
                    onSelected: (_) => setState(() => _selectedDifficulty = null),
                  ),
                  ...WordDifficulty.values.map(
                    (level) => ChoiceChip(
                      label: Text(level.label),
                      selected: _selectedDifficulty == level,
                      onSelected: (_) =>
                          setState(() => _selectedDifficulty = level),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Result count header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    filtered.length == allSaved.length
                        ? '${allSaved.length} saved ${allSaved.length == 1 ? 'word' : 'words'}'
                        : '${filtered.length} of ${allSaved.length} saved',
                    style: theme.textTheme.labelMedium,
                  ),
                  if (_query.isNotEmpty || _selectedDifficulty != null)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                          _selectedDifficulty = null;
                        });
                      },
                      child: const Text('Reset filters'),
                    ),
                ],
              ),

              const SizedBox(height: AppSpacing.xs),

              if (filtered.isEmpty)
                EmptyStateCard(
                  icon: Icons.search_off_rounded,
                  title: 'No matching saved words',
                  subtitle: _query.isNotEmpty
                      ? 'No saved words match "$_query".'
                      : 'No saved words match the selected difficulty level.',
                )
              else
                ...filtered.map((word) {
                  final diffColor = _difficultyColor(word.difficulty);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: LexivoCard(
                      key: ValueKey('saved-word-${word.id}'),
                      padding: AppSpacing.cardPaddingCompact,
                      onTap: () => _openWordDetail(word),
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
                              '${word.phonetic}  •  ${word.partOfSpeech}  •  ${word.category}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            word.definition,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Text(
                                'Tap to revisit details',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ],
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
