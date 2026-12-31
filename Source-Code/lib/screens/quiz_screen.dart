import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../models/word_entry.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

/// Multiple-choice vocabulary quiz with 4 options, validation, and instant feedback.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    this.words = WordEntry.sampleLibrary,
    this.initialDifficulty,
    this.questions,
  });

  final List<WordEntry> words;
  final WordDifficulty? initialDifficulty;
  final List<QuizQuestion>? questions;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _optionLabels = ['A', 'B', 'C', 'D'];

  late WordDifficulty? _selectedDifficulty = widget.initialDifficulty;
  late List<QuizQuestion> _questions = widget.questions ??
      QuizQuestion.generate(
        library: widget.words,
        difficulty: _selectedDifficulty,
      );

  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  bool _isCompleted = false;

  bool get _hasAnswered => _selectedOptionIndex != null;

  Color _difficultyColor(WordDifficulty difficulty) {
    return switch (difficulty) {
      WordDifficulty.beginner => AppColors.success,
      WordDifficulty.intermediate => AppColors.warning,
      WordDifficulty.advanced => AppColors.error,
    };
  }

  void _selectDifficulty(WordDifficulty? difficulty) {
    setState(() {
      _selectedDifficulty = difficulty;
      _questions = QuizQuestion.generate(
        library: widget.words,
        difficulty: difficulty,
      );
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _score = 0;
      _isCompleted = false;
    });
  }

  void _selectOption(int index) {
    if (_hasAnswered || _isCompleted) return;
    final question = _questions[_currentIndex];
    setState(() {
      _selectedOptionIndex = index;
      if (question.isCorrect(index)) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (!_hasAnswered) return;
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
      });
    } else {
      setState(() => _isCompleted = true);
    }
  }

  void _restartQuiz() {
    setState(() {
      _questions = widget.questions ??
          QuizQuestion.generate(
            library: widget.words,
            difficulty: _selectedDifficulty,
          );
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _score = 0;
      _isCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Vocabulary Quiz')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          if (widget.questions == null) ...[
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedDifficulty == null,
                  onSelected: (_) => _selectDifficulty(null),
                ),
                ...WordDifficulty.values.map(
                  (level) => ChoiceChip(
                    label: Text(level.label),
                    selected: _selectedDifficulty == level,
                    onSelected: (_) => _selectDifficulty(level),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_questions.isEmpty)
            const LexivoCard(
              variant: LexivoCardVariant.filled,
              child: Text('Not enough words available to build a quiz.'),
            )
          else if (_isCompleted)
            _buildSummary(context)
          else
            _buildQuestionView(context, theme),
        ],
      ),
    );
  }

  Widget _buildQuestionView(BuildContext context, ThemeData theme) {
    final question = _questions[_currentIndex];
    final word = question.word;
    final diffColor = _difficultyColor(word.difficulty);
    final isDark = theme.brightness == Brightness.dark;
    final isCorrect =
        _hasAnswered && question.isCorrect(_selectedOptionIndex!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress and live score
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge,
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: AppSpacing.borderPill,
              ),
              child: Text(
                'Score: $_score',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppSpacing.borderPill,
          child: LinearProgressIndicator(
            value: (_currentIndex + 1) / _questions.length,
            minHeight: 6,
            backgroundColor: AppColors.primary.withValues(alpha: 0.14),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Question Prompt Card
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
                    'WHAT DOES THIS WORD MEAN?',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      letterSpacing: 0.8,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs + 2,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: AppSpacing.borderPill,
                    ),
                    child: Text(
                      word.difficulty.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                word.term,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              if (word.phonetic.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${word.phonetic}  •  ${word.partOfSpeech}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // 4 Multiple-Choice Options
        ...List.generate(question.options.length, (index) {
          final option = question.options[index];
          final isSelected = _selectedOptionIndex == index;
          final isRightOption = index == question.correctIndex;

          Color borderColor =
              isDark ? AppColors.darkBorder : AppColors.lightBorder;
          Color bgColor =
              isDark ? AppColors.darkSurface : AppColors.lightSurface;
          Color badgeColor = AppColors.primary;
          IconData? statusIcon;

          if (_hasAnswered) {
            if (isRightOption) {
              borderColor = AppColors.success;
              bgColor = AppColors.success.withValues(alpha: 0.12);
              badgeColor = AppColors.success;
              statusIcon = Icons.check_circle_rounded;
            } else if (isSelected && !isRightOption) {
              borderColor = AppColors.error;
              bgColor = AppColors.error.withValues(alpha: 0.12);
              badgeColor = AppColors.error;
              statusIcon = Icons.cancel_rounded;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: InkWell(
              key: ValueKey('quiz-option-$index'),
              borderRadius: AppSpacing.borderLg,
              onTap: _hasAnswered ? null : () => _selectOption(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: AppSpacing.cardPaddingCompact,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: AppSpacing.borderLg,
                  border: Border.all(
                    color: borderColor,
                    width: _hasAnswered && (isRightOption || isSelected) ? 2 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: AppSpacing.borderSm,
                      ),
                      child: Text(
                        _optionLabels[index],
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: badgeColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          option,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    if (statusIcon != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Icon(statusIcon, color: badgeColor, size: 22),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),

        // Instant Feedback Banner
        if (_hasAnswered) ...[
          const SizedBox(height: AppSpacing.xs),
          Container(
            key: const ValueKey('quiz-feedback-banner'),
            padding: AppSpacing.cardPaddingCompact,
            decoration: BoxDecoration(
              color: (isCorrect ? AppColors.success : AppColors.error)
                  .withValues(alpha: 0.12),
              borderRadius: AppSpacing.borderLg,
              border: Border.all(
                color: (isCorrect ? AppColors.success : AppColors.error)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.info_outline_rounded,
                      color: isCorrect ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      isCorrect ? 'Correct answer!' : 'Not quite right',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isCorrect ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isCorrect
                      ? 'Great job! "${word.term}" means: ${word.definition}'
                      : 'Correct answer: ${word.definition}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (word.displayExamples.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs + 2),
                  Text(
                    'Example: "${word.displayExamples.first.sentence}"',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LexivoButton(
            key: const ValueKey('quiz-next-button'),
            label: _currentIndex < _questions.length - 1
                ? 'Next question'
                : 'See results',
            icon: _currentIndex < _questions.length - 1
                ? Icons.arrow_forward_rounded
                : Icons.emoji_events_outlined,
            expand: true,
            onPressed: _nextQuestion,
          ),
        ] else ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Select one option above to check your answer.',
            style: theme.textTheme.bodySmall?.copyWith(color: diffColor),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final total = _questions.length;
    final percent = total == 0 ? 0 : ((_score / total) * 100).round();
    final Color accent = percent >= 80
        ? AppColors.success
        : percent >= 50
            ? AppColors.warning
            : AppColors.error;

    final String message = percent >= 80
        ? 'Excellent work! You have a strong grasp of these words.'
        : percent >= 50
            ? 'Good progress! A quick review will lock these in.'
            : 'Keep practicing — flashcards can help reinforce the tricky words.';

    return LexivoCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.emoji_events_rounded, color: accent, size: 36),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Quiz Complete!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$_score / $total correct ($percent%)',
            style: theme.textTheme.titleLarge?.copyWith(color: accent),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          LexivoButton(
            key: const ValueKey('quiz-retry-button'),
            label: 'Try again',
            icon: Icons.replay_rounded,
            expand: true,
            onPressed: _restartQuiz,
          ),
          const SizedBox(height: AppSpacing.sm),
          LexivoButton(
            label: 'Back to Practice',
            variant: LexivoButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}
