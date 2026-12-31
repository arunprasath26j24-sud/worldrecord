import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/bookmark_service.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/lexivo_card.dart';
import 'word_detail_screen.dart';

/// Instant vocabulary search screen with suggestions and matching word results.
class VocabularySearchScreen extends StatefulWidget {
  const VocabularySearchScreen({
    super.key,
    this.words = WordEntry.sampleLibrary,
    this.initialQuery = '',
    this.initialDifficulty,
    this.bookmarkService,
    this.onToggleFavorite,
  });

  final List<WordEntry> words;
  final String initialQuery;
  final WordDifficulty? initialDifficulty;
  final BookmarkService? bookmarkService;
  final ValueChanged<WordEntry>? onToggleFavorite;

  @override
  State<VocabularySearchScreen> createState() => _VocabularySearchScreenState();
}

class _VocabularySearchScreenState extends State<VocabularySearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  late String _query = widget.initialQuery;
  late WordDifficulty? _selectedDifficulty = widget.initialDifficulty;
  final Set<String> _localFavorites = {};
  final PronunciationService _pronunciationService = PronunciationService();

  static const List<String> _popularSuggestions = [
    'Eloquent',
    'Resilient',
    'Academic',
    'Business',
    'Travel',
    'Idioms',
  ];

  @override
  void dispose() {
    _pronunciationService.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _applySuggestion(String suggestion) {
    _controller.text = suggestion;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    setState(() => _query = suggestion);
  }

  Future<void> _toggleFavorite(WordEntry entry) async {
    final service = widget.bookmarkService;
    if (service != null) {
      final saved = await service.toggle(entry.id);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved
                  ? 'Saved "${entry.term}" to favorites'
                  : 'Removed "${entry.term}" from saved',
            ),
          ),
        );
    } else {
      setState(() {
        if (_localFavorites.contains(entry.id)) {
          _localFavorites.remove(entry.id);
        } else {
          _localFavorites.add(entry.id);
        }
      });
    }
    widget.onToggleFavorite?.call(entry);
  }

  bool _isFavorite(WordEntry entry) {
    final service = widget.bookmarkService;
    if (service != null) return service.isBookmarked(entry.id);
    return entry.isFavorite || _localFavorites.contains(entry.id);
  }

  List<WordEntry> get _matchingWords {
    final normalized = _query.trim().toLowerCase();
    return widget.words.where((word) {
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

  List<String> get _liveSuggestions {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) return _popularSuggestions;

    final matches = <String>{};
    for (final word in widget.words) {
      if (word.term.toLowerCase().contains(normalized)) {
        matches.add(word.term);
      }
      for (final syn in word.synonyms) {
        if (syn.toLowerCase().contains(normalized)) {
          matches.add(syn);
        }
      }
    }
    return matches.take(6).toList();
  }

  void _showWordDetails(WordEntry word) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          word: word,
          isFavorite: _isFavorite(word),
          bookmarkService: widget.bookmarkService,
          pronunciationService: _pronunciationService,
          onToggleFavorite: (_) {
            if (widget.bookmarkService == null) {
              _toggleFavorite(word);
            } else {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _matchingWords;
    final suggestions = _liveSuggestions;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Vocabulary')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Instant Search Input
          TextField(
            key: const ValueKey('vocab-search-input'),
            controller: _controller,
            autofocus: false,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search terms, meanings, synonyms, or topics...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      key: const ValueKey('vocab-search-clear'),
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),

          // Difficulty Filter Chips
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                key: const ValueKey('difficulty-filter-all'),
                label: const Text('All'),
                selected: _selectedDifficulty == null,
                onSelected: (_) => setState(() => _selectedDifficulty = null),
              ),
              ...WordDifficulty.values.map(
                (level) => ChoiceChip(
                  key: ValueKey('difficulty-filter-${level.name}'),
                  label: Text(level.label),
                  selected: _selectedDifficulty == level,
                  onSelected: (_) => setState(() => _selectedDifficulty = level),
                ),
              ),
            ],
          ),

          // Suggestions Row
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _query.trim().isEmpty ? 'Suggested searches' : 'Suggestions',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: suggestions.map((suggestion) {
                return ActionChip(
                  avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                  label: Text(suggestion),
                  onPressed: () => _applySuggestion(suggestion),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: AppSpacing.lg),

          // Results Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _query.trim().isEmpty ? 'All words' : 'Matching words',
                style: theme.textTheme.titleLarge,
              ),
              Text(
                '${results.length} found',
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Matching Word Results
          if (results.isEmpty)
            EmptyStateCard(
              icon: Icons.search_off_rounded,
              title: 'No matching words',
              subtitle:
                  'Try another keyword, synonym, or topic instead of "$_query".',
            )
          else
            ...results.map((word) {
              final favorite = _isFavorite(word);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: LexivoCard(
                  padding: AppSpacing.cardPaddingCompact,
                  onTap: () => _showWordDetails(word),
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
                              color: AppColors.secondary.withValues(alpha: 0.12),
                              borderRadius: AppSpacing.borderPill,
                            ),
                            child: Text(
                              word.category,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                          ListenableBuilder(
                            listenable: _pronunciationService,
                            builder: (context, _) {
                              final isPlaying =
                                  _pronunciationService.isPlayingWord(word.id);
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
                            tooltip: favorite ? 'Remove bookmark' : 'Save word',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _toggleFavorite(word),
                            icon: Icon(
                              favorite
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: favorite ? AppColors.primary : null,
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
                      if (word.displayExamples.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs + 2),
                        Text(
                          'e.g. "${word.displayExamples.first.sentence}"',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (word.synonyms.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Synonyms: ${word.synonyms.join(', ')}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
