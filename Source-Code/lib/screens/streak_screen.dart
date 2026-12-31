import 'package:material_ui/material_ui.dart';

import '../services/streak_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

/// Displays consecutive daily learning streak, weekly tracker, and achievement badges.
class StreakScreen extends StatelessWidget {
  const StreakScreen({
    super.key,
    required this.streakService,
  });

  final StreakService streakService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Streak')),
      body: ListenableBuilder(
        listenable: streakService,
        builder: (context, _) {
          final current = streakService.currentStreak;
          final longest = streakService.longestStreak;
          final totalDays = streakService.totalActiveDays;
          final week = streakService.recentWeekStatus();
          final next = streakService.nextAchievement;
          final unlockedCount = streakService.unlockedAchievements.length;

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Streak Hero Card
              LexivoCard(
                variant: LexivoCardVariant.hero,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '$current ${current == 1 ? 'Day' : 'Days'}',
                      key: const ValueKey('streak-current-days'),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Consecutive Learning Streak',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _heroStat(context, 'Longest', '$longest d'),
                        Container(
                          width: 1,
                          height: 28,
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                        _heroStat(context, 'Total active', '$totalDays d'),
                        Container(
                          width: 1,
                          height: 28,
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                        _heroStat(
                          context,
                          'Badges',
                          '$unlockedCount/${StreakAchievement.milestones.length}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Weekly Consecutive Days Row
              LexivoCard(
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Last 7 Days', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: week.map((day) {
                        return Column(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: day.isActive
                                    ? AppColors.warning
                                    : day.isToday
                                        ? AppColors.primary.withValues(alpha: 0.14)
                                        : AppColors.lightBorder.withValues(alpha: 0.35),
                                shape: BoxShape.circle,
                                border: day.isToday
                                    ? Border.all(
                                        color: AppColors.primary,
                                        width: 1.5,
                                      )
                                    : null,
                              ),
                              child: Icon(
                                day.isActive
                                    ? Icons.local_fire_department_rounded
                                    : Icons.remove_rounded,
                                size: 18,
                                color: day.isActive
                                    ? Colors.white
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              day.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: day.isToday
                                    ? AppColors.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Check-in Action
              LexivoButton(
                key: const ValueKey('streak-checkin-button'),
                label: streakService.isActiveToday
                    ? "Today's streak logged"
                    : "Log today's learning",
                icon: streakService.isActiveToday
                    ? Icons.check_circle_rounded
                    : Icons.local_fire_department_outlined,
                variant: streakService.isActiveToday
                    ? LexivoButtonVariant.tonal
                    : LexivoButtonVariant.primary,
                expand: true,
                onPressed: streakService.isActiveToday
                    ? null
                    : () => streakService.recordLearningDay(),
              ),

              // Next Achievement Progress
              if (next != null) ...[
                const SizedBox(height: AppSpacing.lg),
                LexivoCard(
                  variant: LexivoCardVariant.filled,
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(next.icon, color: next.color, size: 20),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'Next: ${next.title}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            '$longest/${next.requiredDays} days',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: next.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: AppSpacing.borderPill,
                        child: LinearProgressIndicator(
                          value: streakService.progressToNext,
                          minHeight: 6,
                          backgroundColor: next.color.withValues(alpha: 0.16),
                          valueColor: AlwaysStoppedAnimation<Color>(next.color),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xl),

              // Achievement Badges List
              Text('Achievements', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              ...StreakAchievement.milestones.map((achievement) {
                final unlocked = streakService.isUnlocked(achievement);
                final remaining = (achievement.requiredDays - longest)
                    .clamp(0, achievement.requiredDays);

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: LexivoCard(
                    key: ValueKey('achievement-${achievement.id}'),
                    padding: AppSpacing.cardPaddingCompact,
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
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
                        const SizedBox(width: AppSpacing.xs),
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
                          )
                        else
                          Text(
                            '$remaining d left',
                            style: theme.textTheme.labelSmall,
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

  Widget _heroStat(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}
