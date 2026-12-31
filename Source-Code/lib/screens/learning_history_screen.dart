import 'package:material_ui/material_ui.dart';

import '../models/learning_history_item.dart';
import '../models/word_entry.dart';
import '../services/bookmark_service.dart';
import '../services/history_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/lexivo_card.dart';
import 'word_detail_screen.dart';

enum _HistoryFilter { all, words, activities }

/// Learning history screen to revisit previously studied words and completed activities.
class LearningHistoryScreen extends StatefulWidget {
  const LearningHistoryScreen({
    super.key,
    required this.historyService,
    this.bookmarkService,
    this.library = WordEntry.sampleLibrary,
  });

  final HistoryService historyService;
  final BookmarkService? bookmarkService;
  final List<WordEntry> library;

  @override
  State<LearningHistoryScreen> createState() => _LearningHistoryScreenState();
}

class _LearningHistoryScreenState extends State<LearningHistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  String _formatTimestamp(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d • $hh:$mm';
  }

  (IconData, Color, String) _metaFor(LearningHistoryType type) {
    return switch (type) {
      LearningHistoryType.word => (
          Icons.menu_book_outlined,
          AppColors.primary,
          'Word',
        ),
      LearningHistoryType.quiz => (
          Icons.quiz_outlined,
          AppColors.tertiary,
          'Quiz',
        ),
      LearningHistoryType.fillBlanks => (
          Icons.edit_note_rounded,
          AppColors.secondary,
          'Blanks',
        ),
      LearningHistoryType.wordMatch => (
          Icons.extension_outlined,
          AppColors.info,
          'Match',
        ),
      LearningHistoryType.dailyChallenge => (
          Icons.bolt_rounded,
          AppColors.warning,
          'Challenge',
        ),
    };
  }

  WordEntry? _findWord(String? wordId) {
    if (wordId == null) return null;
    for (final w in widget.library) {
      if (w.id == wordId) return w;
    }
    return null;
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear history'),
        content: const Text(
          'Remove all studied words and completed activities from your history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-clear-history-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.historyService.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning History'),
        actions: [
          ListenableBuilder(
            listenable: widget.historyService,
            builder: (context, _) {
              if (widget.historyService.items.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                key: const ValueKey('clear-history-button'),
                tooltip: 'Clear history',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _confirmClear,
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.historyService,
        builder: (context, _) {
          final allItems = widget.historyService.items;
          final filtered = switch (_filter) {
            _HistoryFilter.all => allItems,
            _HistoryFilter.words => widget.historyService.studiedWords,
            _HistoryFilter.activities =>
              widget.historyService.completedActivities,
          };

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Filter Chips
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    key: const ValueKey('history-filter-all'),
                    label: Text('All (${allItems.length})'),
                    selected: _filter == _HistoryFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _HistoryFilter.all),
                  ),
                  ChoiceChip(
                    key: const ValueKey('history-filter-words'),
                    label: Text(
                      'Words (${widget.historyService.studiedWords.length})',
                    ),
                    selected: _filter == _HistoryFilter.words,
                    onSelected: (_) =>
                        setState(() => _filter = _HistoryFilter.words),
                  ),
                  ChoiceChip(
                    key: const ValueKey('history-filter-activities'),
                    label: Text(
                      'Activities (${widget.historyService.completedActivities.length})',
                    ),
                    selected: _filter == _HistoryFilter.activities,
                    onSelected: (_) =>
                        setState(() => _filter = _HistoryFilter.activities),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              if (filtered.isEmpty)
                const EmptyStateCard(
                  icon: Icons.history_rounded,
                  title: 'No learning history yet',
                  subtitle:
                      'Words you study and quizzes or activities you finish will appear here.',
                )
              else
                ...filtered.map((item) {
                  final (icon, color, badgeLabel) = _metaFor(item.type);
                  final word = item.type.isWord ? _findWord(item.wordId) : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: LexivoCard(
                      padding: AppSpacing.cardPaddingCompact,
                      onTap: word == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => WordDetailScreen(
                                    word: word,
                                    bookmarkService: widget.bookmarkService,
                                  ),
                                ),
                              );
                            },
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: AppSpacing.borderMd,
                            ),
                            child: Icon(icon, color: color, size: 22),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: theme.textTheme.titleMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.12),
                                        borderRadius: AppSpacing.borderPill,
                                      ),
                                      child: Text(
                                        item.scoreLabel ?? badgeLabel,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.subtitle,
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatTimestamp(item.timestamp),
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          if (word != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            const Icon(Icons.chevron_right_rounded),
                          ],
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
