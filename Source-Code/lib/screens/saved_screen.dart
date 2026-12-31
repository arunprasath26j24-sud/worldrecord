import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/lexivo_button.dart';

/// Saved screen showing bookmarked and favorite vocabulary words.
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    this.onExplore,
  });

  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EmptyStateCard(
                icon: Icons.bookmark_border_rounded,
                title: 'No saved words yet',
                subtitle:
                    'Bookmark words while exploring or practicing to review them here anytime.',
              ),
              if (onExplore != null) ...[
                const SizedBox(height: AppSpacing.lg),
                LexivoButton(
                  label: 'Explore topics',
                  icon: Icons.explore_outlined,
                  variant: LexivoButtonVariant.tonal,
                  onPressed: onExplore,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
