import 'package:material_ui/material_ui.dart';

import '../models/onboarding_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_logo.dart';
import '../widgets/onboarding_illustration.dart';

/// Multi-page onboarding screen introducing Lexivo's core features.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
  });

  final VoidCallback onComplete;

  static const List<OnboardingItem> pages = [
    OnboardingItem(
      badge: 'PERSONAL LEXICON',
      title: 'Build your own word library',
      description:
          'Save new words with clear definitions, real-world examples, and favorites — neatly organized for quick review anytime.',
      accentColor: AppColors.primary,
      illustration: OnboardingIllustrationType.vocabulary,
    ),
    OnboardingItem(
      badge: 'ACTIVE PRACTICE',
      title: 'Master words with flashcards',
      description:
          'Reinforce memory through bite-sized flashcard sessions designed to turn unfamiliar terms into everyday fluency.',
      accentColor: AppColors.tertiary,
      illustration: OnboardingIllustrationType.flashcards,
    ),
    OnboardingItem(
      badge: 'OFFLINE-FIRST',
      title: 'Track progress everywhere',
      description:
          'Your vocabulary and streaks stay safely on your device so you can keep learning even without an internet connection.',
      accentColor: AppColors.secondary,
      illustration: OnboardingIllustrationType.progress,
    ),
  ];

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  bool get _isLastPage => _currentIndex == OnboardingScreen.pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleNext() {
    if (_isLastPage) {
      widget.onComplete();
    } else {
      _goToPage(_currentIndex + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = OnboardingScreen.pages;
    final activeColor = pages[_currentIndex].accentColor;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: brand mark & Skip action
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LexivoBrandHeader(logoSize: 30),
                  if (!_isLastPage)
                    LexivoButton(
                      label: 'Skip',
                      variant: LexivoButtonVariant.ghost,
                      onPressed: widget.onComplete,
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),

            // Swipeable feature slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final item = pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OnboardingIllustration(
                          type: item.illustration,
                          accentColor: item.accentColor,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs + 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.accentColor.withValues(alpha: 0.12),
                            borderRadius: AppSpacing.borderPill,
                          ),
                          child: Text(
                            item.badge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: item.accentColor,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          item.title,
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          item.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Indicator dots + Back / Next / Get Started navigation
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (index) {
                      final isActive = index == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                        width: isActive ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? activeColor
                              : activeColor.withValues(alpha: 0.24),
                          borderRadius: AppSpacing.borderPill,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      if (_currentIndex > 0) ...[
                        Expanded(
                          child: LexivoButton(
                            label: 'Back',
                            variant: LexivoButtonVariant.secondary,
                            onPressed: () => _goToPage(_currentIndex - 1),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        flex: 2,
                        child: LexivoButton(
                          label: _isLastPage ? 'Get Started' : 'Next',
                          icon: _isLastPage
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          expand: true,
                          onPressed: _handleNext,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
