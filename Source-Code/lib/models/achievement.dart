import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum AchievementCategory {
  vocabulary('Vocabulary'),
  quiz('Quiz'),
  streak('Streak'),
  activities('Activities');

  const AchievementCategory(this.label);

  final String label;
}

/// Represents a badge and XP reward earned by reaching a learning milestone.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.target,
    required this.rewardXp,
    required this.rewardTitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final int target;
  final int rewardXp;
  final String rewardTitle;
  final IconData icon;
  final Color color;

  static const List<Achievement> catalog = [
    Achievement(
      id: 'first_word',
      title: 'Word Explorer',
      description: 'Learn your very first vocabulary word.',
      category: AchievementCategory.vocabulary,
      target: 1,
      rewardXp: 30,
      rewardTitle: 'Starter Badge',
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
    ),
    Achievement(
      id: 'word_collector',
      title: 'Word Collector',
      description: 'Save 5 favorite words to your bookmarks.',
      category: AchievementCategory.vocabulary,
      target: 5,
      rewardXp: 50,
      rewardTitle: 'Bookmark Ribbon',
      icon: Icons.bookmark_rounded,
      color: AppColors.secondary,
    ),
    Achievement(
      id: 'vocab_scholar',
      title: 'Lexivo Scholar',
      description: 'Learn 10 vocabulary words in total.',
      category: AchievementCategory.vocabulary,
      target: 10,
      rewardXp: 100,
      rewardTitle: 'Silver Scholar',
      icon: Icons.school_rounded,
      color: AppColors.tertiary,
    ),
    Achievement(
      id: 'first_quiz',
      title: 'Quiz Challenger',
      description: 'Complete your first vocabulary quiz.',
      category: AchievementCategory.quiz,
      target: 1,
      rewardXp: 40,
      rewardTitle: 'Quiz Pin',
      icon: Icons.quiz_rounded,
      color: AppColors.info,
    ),
    Achievement(
      id: 'quiz_master',
      title: 'Accuracy Star',
      description: 'Reach 80% or higher quiz accuracy.',
      category: AchievementCategory.quiz,
      target: 80,
      rewardXp: 120,
      rewardTitle: 'Gold Star',
      icon: Icons.star_rounded,
      color: AppColors.warning,
    ),
    Achievement(
      id: 'streak_3',
      title: '3-Day Streak',
      description: 'Keep learning for 3 consecutive days.',
      category: AchievementCategory.streak,
      target: 3,
      rewardXp: 60,
      rewardTitle: 'Flame Badge',
      icon: Icons.local_fire_department_rounded,
      color: AppColors.warning,
    ),
    Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Maintain a 7-day consecutive learning streak.',
      category: AchievementCategory.streak,
      target: 7,
      rewardXp: 150,
      rewardTitle: 'Crown Trophy',
      icon: Icons.emoji_events_rounded,
      color: AppColors.success,
    ),
    Achievement(
      id: 'daily_finisher',
      title: 'Daily Finisher',
      description: 'Complete 3 daily activities or challenges.',
      category: AchievementCategory.activities,
      target: 3,
      rewardXp: 80,
      rewardTitle: 'Consistency Medal',
      icon: Icons.bolt_rounded,
      color: AppColors.secondary,
    ),
  ];
}
