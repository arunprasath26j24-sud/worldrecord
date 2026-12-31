import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

/// Captures a learner's selected answer for a single quiz question.
class QuizAnswerRecord {
  const QuizAnswerRecord({
    required this.question,
    required this.selectedIndex,
  });

  final QuizQuestion question;
  final int selectedIndex;

  bool get isCorrect => question.isCorrect(selectedIndex);
  String get selectedOption => question.options[selectedIndex];
  String get correctOption => question.correctOption;
}

enum _ReviewFilter { all, correct, wrong }

/// Dedicated quiz results screen showing score, correct/wrong counts, feedback, and answer review.
class QuizResultsScreen extends StatefulWidget {
  const QuizResultsScreen({
    super.key,
    required this.answers,
    required this.onRetry,
    this.onDone,
  });

  final List<QuizAnswerRecord> answers;
  final VoidCallback onRetry;
  final VoidCallback? onDone;

  @override
  State<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends State<QuizResultsScreen> {
  _ReviewFilter _filter = _ReviewFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.answers.length;
    final correctCount = widget.answers.where((a) => a.isCorrect).length;
    final wrongCount = total - correctCount;
    final percent = total == 0 ? 0 : ((correctCount / total) * 100).round();

    final (Color accent, IconData badgeIcon, String headline, String feedback) =
        switch (percent) {
      >= 90 => (
          AppColors.success,
          Icons.emoji_events_rounded,
          'Outstanding!',
          'You mastered nearly every word in this quiz. Ready for a harder level?',
        ),
      >= 70 => (
          AppColors.primary,
          Icons.thumb_up_alt_rounded,
          'Great Progress!',
          'Strong understanding overall. Review the missed words below to reach 100%.',
        ),
      >= 50 => (
          AppColors.warning,
          Icons.trending_up_rounded,
          'Good Effort!',
          'You are building solid momentum. A quick flashcard review will help lock these in.',
        ),
      _ => (
          AppColors.error,
          Icons.refresh_rounded,
          'Keep Practicing!',
          'Every quiz strengthens memory. Check the correct answers below and try again.',
        ),
    };

    final filteredAnswers = widget.answers.where((record) {
      return switch (_filter) {
        _ReviewFilter.all => true,
        _ReviewFilter.correct => record.isCorrect,
        _ReviewFilter.wrong => !record.isCorrect,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Performance Hero Card
          LexivoCard(
            variant: LexivoCardVariant.surface,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(badgeIcon, color: accent, size: 38),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  headline,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '$percent% Accuracy',
                  key: const ValueKey('quiz-results-percentage'),
                  style: theme.textTheme.titleLarge?.copyWith(color: accent),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  feedback,
                  key: const ValueKey('quiz-results-feedback'),
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: AppSpacing.borderPill,
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : correctCount / total,
                    minHeight: 8,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Score / Correct / Wrong Summary Row
          Row(
            children: [
              Expanded(
                child: _ResultStatCard(
                  label: 'Score',
                  value: '$correctCount/$total',
                  color: AppColors.primary,
                  icon: Icons.star_outline_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ResultStatCard(
                  key: const ValueKey('quiz-results-correct-card'),
                  label: 'Correct',
                  value: '$correctCount',
                  color: AppColors.success,
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ResultStatCard(
                  key: const ValueKey('quiz-results-wrong-card'),
                  label: 'Wrong',
                  value: '$wrongCount',
                  color: AppColors.error,
                  icon: Icons.cancel_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // Answer Review Section
          Text('Answer Review', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: Text('All ($total)'),
                selected: _filter == _ReviewFilter.all,
                onSelected: (_) => setState(() => _filter = _ReviewFilter.all),
              ),
              ChoiceChip(
                label: Text('Correct ($correctCount)'),
                selected: _filter == _ReviewFilter.correct,
                onSelected: (_) =>
                    setState(() => _filter = _ReviewFilter.correct),
              ),
              ChoiceChip(
                label: Text('Wrong ($wrongCount)'),
                selected: _filter == _ReviewFilter.wrong,
                onSelected: (_) => setState(() => _filter = _ReviewFilter.wrong),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          if (filteredAnswers.isEmpty)
            LexivoCard(
              variant: LexivoCardVariant.filled,
              child: Text(
                _filter == _ReviewFilter.wrong
                    ? 'No wrong answers — perfect score!'
                    : 'No items in this filter.',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            ...filteredAnswers.map((record) {
              final isRight = record.isCorrect;
              final statusColor = isRight ? AppColors.success : AppColors.error;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: LexivoCard(
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isRight
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: statusColor,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              record.question.word.term,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: AppSpacing.borderPill,
                            ),
                            child: Text(
                              isRight ? 'Correct' : 'Wrong',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Your answer: ${record.selectedOption}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (!isRight) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Correct answer: ${record.correctOption}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: AppSpacing.md),

          LexivoButton(
            key: const ValueKey('quiz-retry-button'),
            label: 'Try again',
            icon: Icons.replay_rounded,
            expand: true,
            onPressed: widget.onRetry,
          ),
          const SizedBox(height: AppSpacing.sm),
          LexivoButton(
            label: 'Back to Practice',
            variant: LexivoButtonVariant.secondary,
            expand: true,
            onPressed: widget.onDone ?? () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  const _ResultStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LexivoCard(
      padding: AppSpacing.cardPaddingCompact,
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(color: color),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
