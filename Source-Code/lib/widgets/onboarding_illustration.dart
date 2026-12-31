import 'package:material_ui/material_ui.dart';

import '../models/onboarding_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Layered vector-style feature illustrations for Lexivo onboarding slides.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
    required this.accentColor,
  });

  final OnboardingIllustrationType type;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return SizedBox(
      width: 260,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ambient backdrop circle
          Container(
            width: 204,
            height: 204,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: isDark ? 0.16 : 0.10),
            ),
          ),
          // Inner decorative ring
          Container(
            width: 158,
            height: 158,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accentColor.withValues(alpha: 0.22),
                width: 1.5,
              ),
            ),
          ),
          // Feature-specific centerpiece
          switch (type) {
            OnboardingIllustrationType.vocabulary => _VocabularyCardGraphic(
                surface: surface,
                border: border,
                accent: accentColor,
              ),
            OnboardingIllustrationType.flashcards => _FlashcardGraphic(
                surface: surface,
                border: border,
                accent: accentColor,
              ),
            OnboardingIllustrationType.progress => _ProgressGraphic(
                surface: surface,
                border: border,
                accent: accentColor,
              ),
          },
        ],
      ),
    );
  }
}

class _VocabularyCardGraphic extends StatelessWidget {
  const _VocabularyCardGraphic({
    required this.surface,
    required this.border,
    required this.accent,
  });

  final Color surface;
  final Color border;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.rotate(
          angle: -0.09,
          child: _miniCard(surface: surface, border: border, width: 148, height: 112),
        ),
        Transform.translate(
          offset: const Offset(10, -4),
          child: Transform.rotate(
            angle: 0.05,
            child: Container(
              width: 156,
              height: 120,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: AppSpacing.borderLg,
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.16),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: AppSpacing.borderSm,
                    ),
                    child: Icon(Icons.menu_book_rounded, color: accent, size: 22),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _bar(width: 92, height: 10, color: accent),
                  const SizedBox(height: AppSpacing.xs),
                  _bar(width: 118, height: 7, color: border),
                  const SizedBox(height: AppSpacing.xxs + 2),
                  _bar(width: 84, height: 7, color: border),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 28,
          right: 26,
          child: _floatingBadge(icon: Icons.add_rounded, color: AppColors.secondary),
        ),
      ],
    );
  }
}

class _FlashcardGraphic extends StatelessWidget {
  const _FlashcardGraphic({
    required this.surface,
    required this.border,
    required this.accent,
  });

  final Color surface;
  final Color border;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 170,
          height: 116,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent, AppColors.primary],
            ),
            borderRadius: AppSpacing.borderXl,
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.28),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _bar(width: 56, height: 8, color: Colors.white54),
                  const Icon(Icons.flip_rounded, color: Colors.white, size: 18),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(width: 112, height: 11, color: Colors.white),
                  const SizedBox(height: AppSpacing.xs),
                  _bar(width: 86, height: 7, color: Colors.white70),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 28,
          left: 22,
          child: _floatingBadge(icon: Icons.star_rounded, color: AppColors.warning),
        ),
        Positioned(
          top: 26,
          right: 22,
          child: _floatingBadge(icon: Icons.bolt_rounded, color: AppColors.secondary),
        ),
      ],
    );
  }
}

class _ProgressGraphic extends StatelessWidget {
  const _ProgressGraphic({
    required this.surface,
    required this.border,
    required this.accent,
  });

  final Color surface;
  final Color border;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 168,
          height: 126,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: AppSpacing.borderLg,
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.16),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _chartBar(height: 28, color: accent.withValues(alpha: 0.35)),
                    _chartBar(height: 44, color: accent.withValues(alpha: 0.55)),
                    _chartBar(height: 36, color: accent.withValues(alpha: 0.45)),
                    _chartBar(height: 62, color: accent.withValues(alpha: 0.78)),
                    _chartBar(height: 76, color: accent),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              _bar(width: double.infinity, height: 4, color: border),
            ],
          ),
        ),
        Positioned(
          top: 22,
          right: 26,
          child: _floatingBadge(icon: Icons.check_rounded, color: AppColors.success),
        ),
        Positioned(
          bottom: 24,
          left: 24,
          child: _floatingBadge(
            icon: Icons.local_fire_department_rounded,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

Widget _miniCard({
  required Color surface,
  required Color border,
  required double width,
  required double height,
}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: surface.withValues(alpha: 0.75),
      borderRadius: AppSpacing.borderLg,
      border: Border.all(color: border),
    ),
  );
}

Widget _bar({
  required double width,
  required double height,
  required Color color,
}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: AppSpacing.borderPill,
    ),
  );
}

Widget _chartBar({required double height, required Color color}) {
  return Container(
    width: 16,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
    ),
  );
}

Widget _floatingBadge({required IconData icon, required Color color}) {
  return Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Icon(icon, color: Colors.white, size: 20),
  );
}
