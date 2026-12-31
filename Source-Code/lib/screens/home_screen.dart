import 'package:material_ui/material_ui.dart';

import '../models/vocabulary_category.dart';
import '../services/bookmark_service.dart';
import '../services/daily_challenge_service.dart';
import '../services/progress_service.dart';
import '../services/streak_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/difficulty_level_section.dart';
import '../widgets/lexivo_card.dart';
import '../widgets/lexivo_logo.dart';
import 'daily_challenge_screen.dart';
import 'progress_dashboard_screen.dart';
import 'streak_screen.dart';
import 'vocabulary_search_screen.dart';

/// Main Home dashboard with greeting, search bar, daily word, stats, and categories.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onStartPractice,
    this.onOpenVocabulary,
    this.userName,
    this.bookmarkService,
    this.challengeService,
    this.progressService,
    this.streakService,
  });

  final VoidCallback onStartPractice;
  final VoidCallback? onOpenVocabulary;
  final String? userName;
  final BookmarkService? bookmarkService;
  final DailyChallengeService? challengeService;
  final ProgressService? progressService;
  final StreakService? streakService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _dailyWordFavorited = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _displayName() {
    final raw = widget.userName?.trim() ?? '';
    if (raw.isEmpty) return 'Learner';
    return raw.split(' ').first;
  }

  List<VocabularyCategory> get _filteredCategories {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) return VocabularyCategory.defaults;
    return VocabularyCategory.defaults.where((cat) {
      return cat.title.toLowerCase().contains(normalized) ||
          cat.subtitle.toLowerCase().contains(normalized);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final categories = _filteredCategories;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Top Greeting Header
          Row(
            children: [
              const LexivoLogo(size: 40),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_greeting()}, ${_displayName()}',
                      style: theme.textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Ready to grow your vocabulary today?',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              InkWell(
                key: const ValueKey('home-streak-pill'),
                borderRadius: AppSpacing.borderPill,
                onTap: widget.streakService == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StreakScreen(
                              streakService: widget.streakService!,
                            ),
                          ),
                        );
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: AppSpacing.borderPill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        '${widget.streakService?.currentStreak ?? 0}d',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Search Bar
          TextField(
            key: const ValueKey('home-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            onSubmitted: (value) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VocabularySearchScreen(
                    initialQuery: value,
                    bookmarkService: widget.bookmarkService,
                  ),
                ),
              );
            },
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search words or categories...',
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

          // Daily Word Hero Card
          LexivoCard(
            variant: LexivoCardVariant.hero,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                        'DAILY WORD',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      key: const ValueKey('daily-word-favorite-button'),
                      tooltip: (widget.bookmarkService?.isBookmarked('w1') ?? _dailyWordFavorited)
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final service = widget.bookmarkService;
                        if (service != null) {
                          service.toggle('w1');
                        }
                        setState(() => _dailyWordFavorited = !_dailyWordFavorited);
                      },
                      icon: Icon(
                        (widget.bookmarkService?.isBookmarked('w1') ?? _dailyWordFavorited)
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Eloquent',
                  style: theme.textTheme.displaySmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '/ˈel.ə.kwənt/  •  adjective',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Fluent, persuasive, and expressive in speaking or writing.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.94),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '"She gave an eloquent speech that inspired the whole room."',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: widget.onStartPractice,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Practice now'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Daily Vocabulary Challenge Card
          if (widget.challengeService != null) ...[
            ListenableBuilder(
              listenable: widget.challengeService!,
              builder: (context, _) {
                final challenge = widget.challengeService!;
                return LexivoCard(
                  key: const ValueKey('home-daily-challenge-card'),
                  padding: AppSpacing.cardPaddingCompact,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DailyChallengeScreen(
                          challengeService: challenge,
                          bookmarkService: widget.bookmarkService,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.xs + 2),
                            decoration: BoxDecoration(
                              color: (challenge.isComplete
                                      ? AppColors.success
                                      : AppColors.secondary)
                                  .withValues(alpha: 0.14),
                              borderRadius: AppSpacing.borderMd,
                            ),
                            child: Icon(
                              challenge.isComplete
                                  ? Icons.check_circle_rounded
                                  : Icons.bolt_rounded,
                              color: challenge.isComplete
                                  ? AppColors.success
                                  : AppColors.secondary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daily Vocabulary Challenge',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  challenge.isComplete
                                      ? 'All ${challenge.totalCount} words completed!'
                                      : '${challenge.completedCount} of ${challenge.totalCount} words completed',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: AppSpacing.borderPill,
                        child: LinearProgressIndicator(
                          value: challenge.progress,
                          minHeight: 6,
                          backgroundColor:
                              AppColors.secondary.withValues(alpha: 0.14),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            challenge.isComplete
                                ? AppColors.success
                                : AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          // Learning Statistics Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Learning Statistics', style: theme.textTheme.titleLarge),
              if (widget.progressService != null)
                TextButton(
                  key: const ValueKey('home-open-progress-button'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProgressDashboardScreen(
                          progressService: widget.progressService!,
                        ),
                      ),
                    );
                  },
                  child: const Text('Dashboard'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.menu_book_outlined,
                  accent: colors.primary,
                  value: '212',
                  label: 'Words saved',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_outlined,
                  accent: AppColors.warning,
                  value: '7 days',
                  label: 'Current streak',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.verified_outlined,
                  accent: AppColors.success,
                  value: '79',
                  label: 'Mastered',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  icon: Icons.insights_rounded,
                  accent: AppColors.secondary,
                  value: '86%',
                  label: 'Quiz accuracy',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // Categories Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Categories', style: theme.textTheme.titleLarge),
              if (widget.onOpenVocabulary != null)
                TextButton(
                  onPressed: widget.onOpenVocabulary,
                  child: const Text('View all'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (categories.isEmpty)
            LexivoCard(
              variant: LexivoCardVariant.filled,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Icon(Icons.search_off_rounded, color: colors.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'No categories match "$_query".',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                return _CategoryCard(
                  category: category,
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
                );
              },
            ),

          const SizedBox(height: AppSpacing.xl),

          // Difficulty-Based Learning Section
          DifficultyLevelSection(bookmarkService: widget.bookmarkService),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color accent;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LexivoCard(
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs + 2),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: AppSpacing.borderMd,
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleLarge),
                Text(
                  label,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    this.onTap,
  });

  final VocabularyCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LexivoCard(
      padding: AppSpacing.cardPaddingCompact,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.12),
                  borderRadius: AppSpacing.borderSm,
                ),
                child: Icon(category.icon, color: category.color, size: 20),
              ),
              Text(
                '${category.wordCount} words',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.title,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xxs / 2),
              Text(
                category.subtitle,
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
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
        ],
      ),
    );
  }
}
