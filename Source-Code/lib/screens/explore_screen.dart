import 'package:material_ui/material_ui.dart';

import '../models/vocabulary_category.dart';
import '../services/bookmark_service.dart';
import '../theme/app_spacing.dart';
import '../widgets/difficulty_level_section.dart';
import '../widgets/lexivo_card.dart';
import 'vocabulary_search_screen.dart';

/// Explore screen for discovering vocabulary topics and word collections.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.bookmarkService});

  final BookmarkService? bookmarkService;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VocabularyCategory> get _categories {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) return VocabularyCategory.defaults;
    return VocabularyCategory.defaults.where((c) {
      return c.title.toLowerCase().contains(normalized) ||
          c.subtitle.toLowerCase().contains(normalized);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = _categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            key: const ValueKey('explore-open-search'),
            tooltip: 'Search vocabulary',
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VocabularySearchScreen(
                    bookmarkService: widget.bookmarkService,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Explore topics & decks...',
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
          const SizedBox(height: AppSpacing.lg),
          Text('Topics', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          if (categories.isEmpty)
            LexivoCard(
              variant: LexivoCardVariant.filled,
              child: Text(
                'No topics match "$_query".',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            ...categories.map(
              (category) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: LexivoCard(
                  padding: AppSpacing.cardPaddingCompact,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VocabularySearchScreen(
                          initialQuery: category.title,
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
                          color: category.color.withValues(alpha: 0.12),
                          borderRadius: AppSpacing.borderMd,
                        ),
                        child: Icon(category.icon, color: category.color),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(category.title, style: theme.textTheme.titleMedium),
                            Text(category.subtitle, style: theme.textTheme.bodySmall),
                            const SizedBox(height: AppSpacing.xs),
                            ClipRRect(
                              borderRadius: AppSpacing.borderPill,
                              child: LinearProgressIndicator(
                                value: category.progress,
                                minHeight: 5,
                                backgroundColor: category.color.withValues(alpha: 0.14),
                                valueColor: AlwaysStoppedAnimation<Color>(category.color),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${category.masteredCount}/${category.wordCount}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          DifficultyLevelSection(bookmarkService: widget.bookmarkService),
        ],
      ),
    );
  }
}
