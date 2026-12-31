import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/vocabulary_category.dart';
import '../models/word_entry.dart';
import '../services/progress_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_card.dart';

/// Learning progress dashboard showing learned words, quizzes, accuracy, and daily activity.
class ProgressDashboardScreen extends StatelessWidget {
  const ProgressDashboardScreen({
    super.key,
    required this.progressService,
    this.totalLibraryWords = 0,
  });

  final ProgressService progressService;
  final int totalLibraryWords;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goalTotal = totalLibraryWords > 0
        ? totalLibraryWords
        : WordEntry.sampleLibrary.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Progress')),
      body: ListenableBuilder(
        listenable: progressService,
        builder: (context, _) {
          final learned = progressService.learnedWordsCount;
          final quizzes = progressService.completedQuizzes;
          final accuracy = progressService.accuracyPercent;
          final todayCount = progressService.todayActivityCount;
          final week = progressService.recentWeekActivity();
          final maxBar = week.fold<int>(
            1,
            (current, entry) => math.max(current, entry.count),
          );
          final masteryRatio =
              goalTotal == 0 ? 0.0 : (learned / goalTotal).clamp(0.0, 1.0);

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Mastery Hero Card
              LexivoCard(
                variant: LexivoCardVariant.hero,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OVERALL MASTERY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${(masteryRatio * 100).round()}% Complete',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '$learned of $goalTotal core words learned',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: AppSpacing.borderPill,
                      child: LinearProgressIndicator(
                        value: masteryRatio,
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

              // 2x2 Key Metrics Grid
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      key: const ValueKey('progress-learned-card'),
                      icon: Icons.menu_book_outlined,
                      color: AppColors.primary,
                      value: '$learned',
                      label: 'Learned words',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _MetricCard(
                      key: const ValueKey('progress-quizzes-card'),
                      icon: Icons.quiz_outlined,
                      color: AppColors.tertiary,
                      value: '$quizzes',
                      label: 'Quizzes done',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      key: const ValueKey('progress-accuracy-card'),
                      icon: Icons.insights_rounded,
                      color: AppColors.success,
                      value: '$accuracy%',
                      label: 'Quiz accuracy',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _MetricCard(
                      key: const ValueKey('progress-today-card'),
                      icon: Icons.bolt_rounded,
                      color: AppColors.warning,
                      value: '$todayCount',
                      label: "Today's activity",
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              // Daily Activity Chart (Last 7 Days)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daily Activity', style: theme.textTheme.titleLarge),
                  Text(
                    '${progressService.totalWeeklyActivity} this week',
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              LexivoCard(
                key: const ValueKey('progress-daily-chart'),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SizedBox(
                  height: 150,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: week.map((entry) {
                      final heightFactor =
                          entry.count == 0 ? 0.08 : (entry.count / maxBar);
                      final barColor = entry.isToday
                          ? AppColors.primary
                          : entry.count > 0
                              ? AppColors.secondary
                              : AppColors.primary.withValues(alpha: 0.14);

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${entry.count}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: entry.isToday
                                    ? AppColors.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Flexible(
                              child: FractionallySizedBox(
                                heightFactor: heightFactor.clamp(0.08, 1.0),
                                widthFactor: 0.56,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              entry.dayLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: entry.isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: entry.isToday
                                    ? AppColors.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Category Mastery Breakdown
              Text('Category Breakdown', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              ...VocabularyCategory.defaults.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: LexivoCard(
                    padding: AppSpacing.cardPaddingCompact,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(category.icon, color: category.color, size: 18),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                category.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              '${category.masteredCount}/${category.wordCount}',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ClipRRect(
                          borderRadius: AppSpacing.borderPill,
                          child: LinearProgressIndicator(
                            value: category.progress,
                            minHeight: 6,
                            backgroundColor:
                                category.color.withValues(alpha: 0.14),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(category.color),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LexivoCard(
      padding: AppSpacing.cardPaddingCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppSpacing.borderSm,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(color: color),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
