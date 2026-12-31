import 'package:material_ui/material_ui.dart';

enum OnboardingIllustrationType {
  vocabulary,
  flashcards,
  progress,
}

/// Data model for a single Lexivo onboarding slide.
class OnboardingItem {
  const OnboardingItem({
    required this.badge,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.illustration,
  });

  final String badge;
  final String title;
  final String description;
  final Color accentColor;
  final OnboardingIllustrationType illustration;
}
