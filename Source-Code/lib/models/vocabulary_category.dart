import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Represents a vocabulary topic category displayed on the Home dashboard.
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
      id: 'daily',
      title: 'Daily Life',
      subtitle: 'Everyday essentials',
      icon: Icons.wb_sunny_outlined,
      color: AppColors.primary,
      wordCount: 42,
      masteredCount: 18,
    ),
    VocabularyCategory(
      id: 'business',
      title: 'Business',
      subtitle: 'Work & meetings',
      icon: Icons.business_center_outlined,
      color: AppColors.secondary,
      wordCount: 36,
      masteredCount: 12,
    ),
    VocabularyCategory(
      id: 'academic',
      title: 'Academic',
      subtitle: 'Essays & research',
      icon: Icons.school_outlined,
      color: AppColors.tertiary,
      wordCount: 50,
      masteredCount: 15,
    ),
    VocabularyCategory(
      id: 'travel',
      title: 'Travel',
      subtitle: 'Trips & directions',
      icon: Icons.flight_takeoff_rounded,
      color: AppColors.info,
      wordCount: 28,
      masteredCount: 11,
    ),
    VocabularyCategory(
      id: 'idioms',
      title: 'Idioms',
      subtitle: 'Natural expressions',
      icon: Icons.chat_bubble_outline_rounded,
      color: AppColors.warning,
      wordCount: 24,
      masteredCount: 9,
    ),
    VocabularyCategory(
      id: 'tech',
      title: 'Technology',
      subtitle: 'Digital & product',
      icon: Icons.devices_outlined,
      color: AppColors.success,
      wordCount: 32,
      masteredCount: 14,
    ),
  ];
}
