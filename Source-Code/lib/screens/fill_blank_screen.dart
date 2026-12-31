import 'package:material_ui/material_ui.dart';

import '../models/fill_blank_question.dart';
import '../models/word_entry.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

/// Interactive fill-in-the-blanks activity for practicing vocabulary in context.
class FillBlankScreen extends StatefulWidget {
  const FillBlankScreen({
    super.key,
    this.words = WordEntry.sampleLibrary,
    this.initialDifficulty,
    this.questions,
  });

  final List<WordEntry> words;
  final WordDifficulty? initialDifficulty;
  final List<FillBlankQuestion>? questions;

  @override
  State<FillBlankScreen> createState() => _FillBlankScreenState();
}

class _FillBlankScreenState extends State<FillBlankScreen> {
  late WordDifficulty? _selectedDifficulty = widget.initialDifficulty;
  late List<FillBlankQuestion> _questions = widget.questions ??
      FillBlankQuestion.generate(
        library: widget.words,
        difficulty: _selectedDifficulty,
      );

  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  bool _showHint = false;
  bool _isCompleted = false;

  bool get _hasAnswered => _selectedOptionIndex != null;

  void _selectDifficulty(WordDifficulty? difficulty) {
    setState(() {
      _selectedDifficulty = difficulty;
      _questions = FillBlankQuestion.generate(
        library: widget.words,
        difficulty: difficulty,
      );
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _score = 0;
      _showHint = false;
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
        _showHint = false;
      });
    } else {
      setState(() => _isCompleted = true);
    }
  }

  void _restartActivity() {
    setState(() {
      _questions = widget.questions ??
          FillBlankQuestion.generate(
            library: widget.words,
            difficulty: _selectedDifficulty,
          );
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _score = 0;
      _showHint = false;
      _isCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Fill in the Blanks')),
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
              child: Text('Not enough sentences available for this level.'),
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
    final isDark = theme.brightness == Brightness.dark;
    final isCorrect =
        _hasAnswered && question.isCorrect(_selectedOptionIndex!);

    final displayedSentence = _hasAnswered
        ? question.fullSentence
        : question.sentenceWithBlank;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress and score header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sentence ${_currentIndex + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge,
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.14),
                borderRadius: AppSpacing.borderPill,
              ),
              child: Text(
                'Score: $_score',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.secondary,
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
            backgroundColor: AppColors.secondary.withValues(alpha: 0.14),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Sentence Prompt Card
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
                    'COMPLETE THE SENTENCE',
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
                      question.word.partOfSpeech,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                displayedSentence,
                key: const ValueKey('fill-blank-sentence'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (!_hasAnswered)
                TextButton.icon(
                  key: const ValueKey('fill-blank-hint-button'),
                  onPressed: () => setState(() => _showHint = !_showHint),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(
                    _showHint
                        ? Icons.visibility_off_outlined
                        : Icons.lightbulb_outline_rounded,
                    size: 18,
                  ),
                  label: Text(_showHint ? 'Hide hint' : 'Show meaning hint'),
                ),
              if (_showHint && !_hasAnswered) ...[
                const SizedBox(height: AppSpacing.xs),
                Container(
                  key: const ValueKey('fill-blank-hint-text'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: AppSpacing.borderMd,
                  ),
                  child: Text(
                    'Hint: ${question.word.definition}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.94),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          'Choose the correct word:',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),

        // 4 Word Option Cards (2x2 grid)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: question.options.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 2.35,
          ),
          itemBuilder: (context, index) {
            final option = question.options[index];
            final isSelected = _selectedOptionIndex == index;
            final isRightOption = index == question.correctIndex;

            Color borderColor =
                isDark ? AppColors.darkBorder : AppColors.lightBorder;
            Color bgColor =
                isDark ? AppColors.darkSurface : AppColors.lightSurface;
            Color textColor = theme.colorScheme.onSurface;
            IconData? icon;

            if (_hasAnswered) {
              if (isRightOption) {
                borderColor = AppColors.success;
                bgColor = AppColors.success.withValues(alpha: 0.14);
                textColor = AppColors.success;
                icon = Icons.check_circle_rounded;
              } else if (isSelected && !isRightOption) {
                borderColor = AppColors.error;
                bgColor = AppColors.error.withValues(alpha: 0.14);
                textColor = AppColors.error;
                icon = Icons.cancel_rounded;
              }
            }

            return InkWell(
              key: ValueKey('fill-blank-option-$index'),
              borderRadius: AppSpacing.borderLg,
              onTap: _hasAnswered ? null : () => _selectOption(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: AppSpacing.borderLg,
                  border: Border.all(
                    color: borderColor,
                    width: _hasAnswered && (isRightOption || isSelected) ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        option,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: textColor,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: AppSpacing.xxs + 2),
                      Icon(icon, color: textColor, size: 18),
                    ],
                  ],
                ),
              ),
            );
          },
        ),

        // Instant Feedback Banner
        if (_hasAnswered) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            key: const ValueKey('fill-blank-feedback-banner'),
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
                      isCorrect
                          ? 'Spot on!'
                          : 'Correct word: ${question.correctWord}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isCorrect ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  question.explanation,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LexivoButton(
            key: const ValueKey('fill-blank-next-button'),
            label: _currentIndex < _questions.length - 1
                ? 'Next sentence'
                : 'See results',
            icon: _currentIndex < _questions.length - 1
                ? Icons.arrow_forward_rounded
                : Icons.emoji_events_outlined,
            expand: true,
            onPressed: _nextQuestion,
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
            child: Icon(Icons.edit_note_rounded, color: accent, size: 38),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Activity Complete!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$_score / $total completed ($percent%)',
            style: theme.textTheme.titleLarge?.copyWith(color: accent),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            percent >= 80
                ? 'Great mastery of vocabulary in context!'
                : 'Keep practicing to build confidence using these words in sentences.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          LexivoButton(
            key: const ValueKey('fill-blank-retry-button'),
            label: 'Try again',
            icon: Icons.replay_rounded,
            expand: true,
            onPressed: _restartActivity,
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
