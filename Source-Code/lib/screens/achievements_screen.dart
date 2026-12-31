import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../services/achievement_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_card.dart';

/// Displays earned badges, XP rewards, learner level, and milestone progress.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({
    super.key,
    required this.achievementService,
    required this.metrics,
  });

  final AchievementService achievementService;
  final AchievementMetrics metrics;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  AchievementCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    widget.achievementService.evaluate(widget.metrics);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListenableBuilder(
        listenable: widget.achievementService,
        builder: (context, _) {
          final service = widget.achievementService;
          final items = _selectedCategory == null
              ? Achievement.catalog
              : Achievement.catalog
                  .where((a) => a.category == _selectedCategory)
                  .toList();

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Rewards & Level Hero Card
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
                          'LEVEL ${service.level}',
                          key: const ValueKey('achievements-level'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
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
                          child: Text(
                            '${service.totalXp} XP',
                            key: const ValueKey('achievements-xp'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${service.unlockedCount} of ${service.totalCount} Badges Unlocked',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${service.xpIntoLevel}/${AchievementService.xpPerLevel} XP to Level ${service.level + 1}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: AppSpacing.borderPill,
                      child: LinearProgressIndicator(
                        value: service.levelProgress,
                        minHeight: 7,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Category Filter Chips
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  ...AchievementCategory.values.map(
                    (cat) => ChoiceChip(
                      label: Text(cat.label),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Achievement Cards
              ...items.map((achievement) {
                final unlocked = service.isUnlocked(achievement.id);
                final currentValue = widget.metrics
                    .valueFor(achievement)
                    .clamp(0, achievement.target);
                final ratio = service.progressFor(achievement, widget.metrics);

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: LexivoCard(
                    key: ValueKey('badge-card-${achievement.id}'),
                    padding: AppSpacing.cardPaddingCompact,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? achievement.color.withValues(alpha: 0.16)
                                    : theme.colorScheme.surfaceContainerHighest,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                achievement.icon,
                                color: unlocked
                                    ? achievement.color
                                    : theme.colorScheme.onSurfaceVariant,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    achievement.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    achievement.description,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (unlocked)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs + 2,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.14),
                                  borderRadius: AppSpacing.borderPill,
                                ),
                                child: Text(
                                  'Unlocked',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: AppSpacing.borderPill,
                                child: LinearProgressIndicator(
                                  value: unlocked ? 1.0 : ratio,
                                  minHeight: 6,
                                  backgroundColor:
                                      achievement.color.withValues(alpha: 0.14),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    unlocked
                                        ? AppColors.success
                                        : achievement.color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '$currentValue/${achievement.target}',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Icon(
                              Icons.card_giftcard_rounded,
                              size: 14,
                              color: unlocked
                                  ? achievement.color
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              'Reward: +${achievement.rewardXp} XP • ${achievement.rewardTitle}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: unlocked
                                    ? achievement.color
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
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
