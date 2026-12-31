import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Represents a vocabulary topic category displayed on Home and Explore.
class VocabularyCategory {
  const VocabularyCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.wordCount,
    required this.masteredCount,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int wordCount;
  final int masteredCount;

  double get progress => wordCount == 0 ? 0 : (masteredCount / wordCount).clamp(0, 1);

  static const List<VocabularyCategory> defaults = [
    VocabularyCategory(
      id: 'daily_life',
      title: 'Daily Life',
      subtitle: 'Everyday essentials & habits',
      icon: Icons.wb_sunny_outlined,
      color: AppColors.primary,
      wordCount: 42,
      masteredCount: 18,
    ),
    VocabularyCategory(
      id: 'explanation',
      title: 'Explanation',
      subtitle: 'Clarity, reasoning & examples',
      icon: Icons.lightbulb_outline_rounded,
      color: AppColors.tertiary,
      wordCount: 30,
      masteredCount: 12,
    ),
    VocabularyCategory(
      id: 'business',
      title: 'Business',
      subtitle: 'Work, strategy & meetings',
      icon: Icons.business_center_outlined,
      color: AppColors.secondary,
      wordCount: 36,
      masteredCount: 14,
    ),
    VocabularyCategory(
      id: 'technology',
      title: 'Technology',
      subtitle: 'Digital systems & products',
      icon: Icons.devices_outlined,
      color: AppColors.info,
      wordCount: 32,
      masteredCount: 15,
    ),
    VocabularyCategory(
      id: 'communication',
      title: 'Communication',
      subtitle: 'Speaking, writing & tone',
      icon: Icons.forum_outlined,
      color: AppColors.warning,
      wordCount: 28,
      masteredCount: 11,
    ),
  ];
}
