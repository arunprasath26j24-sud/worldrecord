import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/achievement.dart';

/// Snapshot of learner progress metrics used to evaluate achievements.
class AchievementMetrics {
  const AchievementMetrics({
    this.learnedWords = 0,
    this.bookmarkedWords = 0,
    this.completedQuizzes = 0,
    this.quizAccuracyPercent = 0,
    this.longestStreak = 0,
    this.completedActivities = 0,
  });

  final int learnedWords;
  final int bookmarkedWords;
  final int completedQuizzes;
  final int quizAccuracyPercent;
  final int longestStreak;
  final int completedActivities;

  int valueFor(Achievement achievement) {
    return switch (achievement.id) {
      'first_word' || 'vocab_scholar' => learnedWords,
      'word_collector' => bookmarkedWords,
      'first_quiz' => completedQuizzes,
      'quiz_master' => quizAccuracyPercent,
      'streak_3' || 'streak_7' => longestStreak,
      'daily_finisher' => completedActivities,
      _ => 0,
    };
  }
}

/// Manages unlocked badges, XP rewards, and learner level progression offline.
class AchievementService extends ChangeNotifier {
  static const _unlockedKey = 'lexivo_achievements_unlocked_ids';
  static const int xpPerLevel = 100;

  final Set<String> _unlockedIds = {};

  Set<String> get unlockedIds => Set.unmodifiable(_unlockedIds);
  int get unlockedCount => _unlockedIds.length;
  int get totalCount => Achievement.catalog.length;

  bool isUnlocked(String achievementId) => _unlockedIds.contains(achievementId);

  int get totalXp {
    return Achievement.catalog
        .where((a) => _unlockedIds.contains(a.id))
        .fold<int>(0, (sum, a) => sum + a.rewardXp);
  }

  int get level => (totalXp ~/ xpPerLevel) + 1;
  int get xpIntoLevel => totalXp % xpPerLevel;
  double get levelProgress => xpIntoLevel / xpPerLevel;

  double progressFor(Achievement achievement, AchievementMetrics metrics) {
    if (achievement.target <= 0) return 1.0;
    return (metrics.valueFor(achievement) / achievement.target).clamp(0.0, 1.0);
  }

  /// Loads previously unlocked achievement IDs from local storage.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_unlockedKey) ?? const [];
    _unlockedIds
      ..clear()
      ..addAll(stored);
    notifyListeners();
  }

  /// Evaluates [metrics] and unlocks any newly reached achievements.
  /// Returns the list of newly unlocked achievements.
  Future<List<Achievement>> evaluate(AchievementMetrics metrics) async {
    final newlyUnlocked = <Achievement>[];
    for (final achievement in Achievement.catalog) {
      if (_unlockedIds.contains(achievement.id)) continue;
      if (metrics.valueFor(achievement) >= achievement.target) {
        _unlockedIds.add(achievement.id);
        newlyUnlocked.add(achievement);
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_unlockedKey, _unlockedIds.toList());
      notifyListeners();
    }

    return newlyUnlocked;
  }
}
