import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_spacing.dart';

/// Play/pause pronunciation control bar with progress feedback.
class PronunciationControl extends StatelessWidget {
  const PronunciationControl({
    super.key,
    required this.word,
    required this.service,
    this.onHeroBackground = false,
  });

  final WordEntry word;
  final PronunciationService service;
  final bool onHeroBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final isPlaying = service.isPlayingWord(word.id);
        final isPaused = service.isPausedWord(word.id);
        final isActive = service.isActiveWord(word.id);
        final progress = isActive ? service.progress : 0.0;

        final foreground = onHeroBackground ? Colors.white : colors.primary;
        final mutedText = onHeroBackground
            ? Colors.white.withValues(alpha: 0.80)
            : colors.onSurfaceVariant;
        final trackColor = onHeroBackground
            ? Colors.white.withValues(alpha: 0.24)
            : colors.primary.withValues(alpha: 0.14);
        final buttonBg = onHeroBackground
            ? Colors.white.withValues(alpha: 0.20)
            : colors.primary.withValues(alpha: 0.10);

        final statusLabel = isPlaying
            ? 'Playing pronunciation...'
            : isPaused
                ? 'Paused'
                : 'Tap play to hear pronunciation';

        return Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: onHeroBackground
                ? Colors.white.withValues(alpha: 0.12)
                : colors.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: AppSpacing.borderMd,
          ),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('pronunciation-play-pause-button'),
                tooltip: isPlaying
                    ? 'Pause pronunciation'
                    : isPaused
                        ? 'Resume pronunciation'
                        : 'Play pronunciation',
                onPressed: () => service.toggle(word),
                style: IconButton.styleFrom(
                  backgroundColor: buttonBg,
                  foregroundColor: foreground,
                ),
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      statusLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: mutedText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: AppSpacing.borderPill,
                      child: LinearProgressIndicator(
                        key: const ValueKey('pronunciation-progress-bar'),
                        value: progress,
                        minHeight: 5,
                        backgroundColor: trackColor,
                        valueColor: AlwaysStoppedAnimation<Color>(foreground),
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive) ...[
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  key: const ValueKey('pronunciation-stop-button'),
                  tooltip: 'Stop playback',
                  onPressed: service.stop,
                  visualDensity: VisualDensity.compact,
                  color: foreground,
                  icon: const Icon(Icons.stop_rounded, size: 20),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
