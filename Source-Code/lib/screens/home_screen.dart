import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import '../widgets/lexivo_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onStartPractice});

  final VoidCallback onStartPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          const LexivoBrandHeader(),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Vocabulary & language companion',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xl),
          LexivoCard(
            variant: LexivoCardVariant.hero,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'READY TO LEARN?',
                  style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Build your vocabulary every day',
                  style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: onStartPractice,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start practice'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: LexivoCard(
                  variant: LexivoCardVariant.surface,
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.menu_book_outlined, color: colors.primary),
                      const SizedBox(height: AppSpacing.xs),
                      Text('0', style: theme.textTheme.headlineSmall),
                      Text('Saved words', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: LexivoCard(
                  variant: LexivoCardVariant.surface,
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.local_fire_department_outlined, color: colors.secondary),
                      const SizedBox(height: AppSpacing.xs),
                      Text('0 days', style: theme.textTheme.headlineSmall),
                      Text('Study streak', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LexivoButton(
            label: 'Practice flashcards',
            icon: Icons.style_outlined,
            variant: LexivoButtonVariant.secondary,
            expand: true,
            onPressed: onStartPractice,
          ),
        ],
      ),
    );
  }
}
