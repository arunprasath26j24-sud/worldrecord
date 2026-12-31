import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../models/word_match_pair.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

/// Interactive word-matching activity pairing vocabulary words with meanings.
class WordMatchScreen extends StatefulWidget {
  const WordMatchScreen({
    super.key,
    this.words = WordEntry.sampleLibrary,
    this.initialDifficulty,
    this.round,
  });

  final List<WordEntry> words;
  final WordDifficulty? initialDifficulty;
  final WordMatchRound? round;

  @override
  State<WordMatchScreen> createState() => _WordMatchScreenState();
}

class _WordMatchScreenState extends State<WordMatchScreen> {
  late WordDifficulty? _selectedDifficulty = widget.initialDifficulty;
  late WordMatchRound _round = widget.round ??
      WordMatchRound.generate(
        library: widget.words,
        difficulty: _selectedDifficulty,
      );

  final Set<String> _matchedIds = {};
  String? _selectedWordId;
  String? _lastFeedback;
  bool _lastFeedbackIsError = false;
  int _attempts = 0;

  bool get _isCompleted =>
      _round.pairs.isNotEmpty && _matchedIds.length == _round.pairs.length;

  void _selectDifficulty(WordDifficulty? difficulty) {
    setState(() {
      _selectedDifficulty = difficulty;
      _round = WordMatchRound.generate(
        library: widget.words,
        difficulty: difficulty,
      );
      _resetState();
    });
  }

  void _restartRound() {
    setState(() {
      _round = widget.round ??
          WordMatchRound.generate(
            library: widget.words,
            difficulty: _selectedDifficulty,
          );
      _resetState();
    });
  }

  void _resetState() {
    _matchedIds.clear();
    _selectedWordId = null;
    _lastFeedback = null;
    _lastFeedbackIsError = false;
    _attempts = 0;
  }

  void _onTapWord(WordMatchPair pair) {
    if (_matchedIds.contains(pair.id)) return;
    setState(() {
      _selectedWordId = _selectedWordId == pair.id ? null : pair.id;
      _lastFeedback = null;
    });
  }

  void _onTapMeaning(WordMatchPair meaningPair) {
    if (_matchedIds.contains(meaningPair.id)) return;
    final selectedId = _selectedWordId;
    if (selectedId == null) {
      setState(() {
        _lastFeedback = 'First select a word on the left.';
        _lastFeedbackIsError = false;
      });
      return;
    }

    setState(() {
      _attempts++;
      if (selectedId == meaningPair.id) {
        _matchedIds.add(selectedId);
        _selectedWordId = null;
        _lastFeedback = 'Matched "${meaningPair.term}"!';
        _lastFeedbackIsError = false;
      } else {
        _selectedWordId = null;
        _lastFeedback = 'Not a match — try again!';
        _lastFeedbackIsError = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Word Matching')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          if (widget.round == null) ...[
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
          if (_round.pairs.isEmpty)
            const LexivoCard(
              variant: LexivoCardVariant.filled,
              child: Text('No pairs available for this difficulty level.'),
            )
          else if (_isCompleted)
            _buildSummary(context, theme)
          else
            _buildGameBoard(context, theme),
        ],
      ),
    );
  }

  Widget _buildGameBoard(BuildContext context, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final total = _round.pairs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress and attempts header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Matched ${_matchedIds.length} of $total',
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
                'Attempts: $_attempts',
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
            value: _matchedIds.length / total,
            minHeight: 6,
            backgroundColor: AppColors.primary.withValues(alpha: 0.14),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Tap a word, then tap its matching meaning.',
          style: theme.textTheme.bodySmall,
        ),

        if (_lastFeedback != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            key: const ValueKey('word-match-feedback'),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: (_lastFeedbackIsError ? AppColors.error : AppColors.success)
                  .withValues(alpha: 0.12),
              borderRadius: AppSpacing.borderMd,
              border: Border.all(
                color:
                    (_lastFeedbackIsError ? AppColors.error : AppColors.success)
                        .withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _lastFeedbackIsError
                      ? Icons.close_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 18,
                  color:
                      _lastFeedbackIsError ? AppColors.error : AppColors.success,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    _lastFeedback!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _lastFeedbackIsError
                          ? AppColors.error
                          : AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.md),

        // Column headers
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Text('WORDS', style: theme.textTheme.labelSmall),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 3,
              child: Text('MEANINGS', style: theme.textTheme.labelSmall),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),

        // Two-column matching board
        ...List.generate(_round.pairs.length, (index) {
          final wordPair = _round.pairs[index];
          final meaningPair = _round.shuffledMeanings[index];

          final isWordMatched = _matchedIds.contains(wordPair.id);
          final isWordSelected = _selectedWordId == wordPair.id;
          final isMeaningMatched = _matchedIds.contains(meaningPair.id);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left word tile
                  Expanded(
                    flex: 2,
                    child: InkWell(
                      key: ValueKey('match-word-${wordPair.id}'),
                      borderRadius: AppSpacing.borderMd,
                      onTap: isWordMatched ? null : () => _onTapWord(wordPair),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isWordMatched
                              ? AppColors.success.withValues(alpha: 0.14)
                              : isWordSelected
                                  ? AppColors.primary.withValues(alpha: 0.14)
                                  : isDark
                                      ? AppColors.darkSurface
                                      : AppColors.lightSurface,
                          borderRadius: AppSpacing.borderMd,
                          border: Border.all(
                            color: isWordMatched
                                ? AppColors.success
                                : isWordSelected
                                    ? AppColors.primary
                                    : isDark
                                        ? AppColors.darkBorder
                                        : AppColors.lightBorder,
                            width: (isWordMatched || isWordSelected) ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                wordPair.term,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: isWordMatched
                                      ? AppColors.success
                                      : isWordSelected
                                          ? AppColors.primary
                                          : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            if (isWordMatched)
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: AppColors.success,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Right meaning tile
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      key: ValueKey('match-meaning-${meaningPair.id}'),
                      borderRadius: AppSpacing.borderMd,
                      onTap: isMeaningMatched
                          ? null
                          : () => _onTapMeaning(meaningPair),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isMeaningMatched
                              ? AppColors.success.withValues(alpha: 0.14)
                              : isDark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSurface,
                          borderRadius: AppSpacing.borderMd,
                          border: Border.all(
                            color: isMeaningMatched
                                ? AppColors.success
                                : isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                            width: isMeaningMatched ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                meaningPair.meaning,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isMeaningMatched
                                      ? AppColors.success
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            if (isMeaningMatched) ...[
                              const SizedBox(width: AppSpacing.xxs),
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: AppColors.success,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: AppSpacing.sm),
        LexivoButton(
          label: 'Reset board',
          icon: Icons.refresh_rounded,
          variant: LexivoButtonVariant.ghost,
          onPressed: _restartRound,
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context, ThemeData theme) {
    final total = _round.pairs.length;
    final accuracy = _attempts == 0 ? 100 : ((total / _attempts) * 100).round();

    return LexivoCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.extension_rounded,
              color: AppColors.success,
              size: 36,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Matching Complete!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$total pairs matched in $_attempts attempts ($accuracy%)',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.success,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Nice work! Connecting words directly to meanings strengthens recall.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          LexivoButton(
            key: const ValueKey('word-match-retry-button'),
            label: 'Play again',
            icon: Icons.replay_rounded,
            expand: true,
            onPressed: _restartRound,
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
