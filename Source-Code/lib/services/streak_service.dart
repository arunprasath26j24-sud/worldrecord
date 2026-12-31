import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';

/// Milestone achievement unlocked by reaching consecutive learning days.
class StreakAchievement {
  const StreakAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredDays,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String description;
  final int requiredDays;
  final IconData icon;
  final Color color;

  static const List<StreakAchievement> milestones = [
    StreakAchievement(
      id: 'streak_1',
      title: 'First Spark',
      description: 'Complete your first day of learning.',
      requiredDays: 1,
      icon: Icons.bolt_rounded,
      color: AppColors.secondary,
    ),
    StreakAchievement(
      id: 'streak_3',
      title: '3-Day Starter',
      description: 'Learn for 3 consecutive days.',
      requiredDays: 3,
      icon: Icons.local_fire_department_rounded,
      color: AppColors.warning,
    ),
    StreakAchievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Keep your streak alive for a full week.',
      requiredDays: 7,
      icon: Icons.military_tech_rounded,
      color: AppColors.primary,
    ),
    StreakAchievement(
      id: 'streak_14',
      title: 'Two-Week Pro',
      description: 'Build strong consistency for 14 straight days.',
      requiredDays: 14,
      icon: Icons.workspace_premium_rounded,
      color: AppColors.tertiary,
    ),
    StreakAchievement(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Reach an incredible 30-day learning streak.',
      requiredDays: 30,
      icon: Icons.emoji_events_rounded,
      color: AppColors.success,
    ),
  ];
}

/// Day status entry used for rendering the weekly streak tracker.
class StreakDayStatus {
  const StreakDayStatus({
    required this.label,
    required this.dateKey,
    required this.isActive,
    required this.isToday,
  });

  final String label;
  final String dateKey;
  final bool isActive;
  final bool isToday;
}

/// Tracks consecutive daily learning streaks and milestone achievements offline.
class StreakService extends ChangeNotifier {
  StreakService({DateTime? clockDate}) : _clockDate = clockDate;

  static const _currentKey = 'lexivo_streak_current';
  static const _longestKey = 'lexivo_streak_longest';
  static const _activeDatesKey = 'lexivo_streak_active_dates';
  static const _lastActiveKey = 'lexivo_streak_last_active';

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  final DateTime? _clockDate;
  int _currentStreak = 0;
  int _longestStreak = 0;
  String? _lastActiveDateKey;
  final Set<String> _activeDateKeys = {};

  DateTime get today {
    final now = _clockDate ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String get todayKey => formatDate(today);

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;
  int get totalActiveDays => _activeDateKeys.length;
  bool get isActiveToday => _activeDateKeys.contains(todayKey);

  bool isUnlocked(StreakAchievement achievement) {
    return _longestStreak >= achievement.requiredDays;
  }

  List<StreakAchievement> get unlockedAchievements =>
      StreakAchievement.milestones.where(isUnlocked).toList();

  StreakAchievement? get nextAchievement {
    for (final milestone in StreakAchievement.milestones) {
      if (!isUnlocked(milestone)) return milestone;
    }
    return null;
  }

  double get progressToNext {
    final next = nextAchievement;
    if (next == null) return 1.0;
    return (_longestStreak / next.requiredDays).clamp(0.0, 1.0);
  }

  /// Returns the last 7 calendar days with active flags.
  List<StreakDayStatus> recentWeekStatus() {
    final todayDate = today;
    return List.generate(7, (index) {
      final date = todayDate.subtract(Duration(days: 6 - index));
      final key = formatDate(date);
      return StreakDayStatus(
        label: _dayLetters[date.weekday - 1],
        dateKey: key,
        isActive: _activeDateKeys.contains(key),
        isToday: index == 6,
      );
    });
  }

  /// Loads streak history from local storage and resets broken streaks.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _currentStreak = prefs.getInt(_currentKey) ?? 0;
    _longestStreak = prefs.getInt(_longestKey) ?? 0;
    _lastActiveDateKey = prefs.getString(_lastActiveKey);
    final storedDates = prefs.getStringList(_activeDatesKey) ?? const [];
    _activeDateKeys
      ..clear()
      ..addAll(storedDates);

    final yesterdayKey = formatDate(today.subtract(const Duration(days: 1)));
    if (_lastActiveDateKey != null &&
        _lastActiveDateKey != todayKey &&
        _lastActiveDateKey != yesterdayKey) {
      _currentStreak = 0;
    }

    notifyListeners();
  }

  /// Marks [date] (defaults to today) as an active learning day.
  Future<void> recordLearningDay([DateTime? date]) async {
    final target = date == null
        ? today
        : DateTime(date.year, date.month, date.day);
    final targetKey = formatDate(target);

    if (_activeDateKeys.contains(targetKey)) return;

    final yesterdayKey = formatDate(target.subtract(const Duration(days: 1)));
    if (_lastActiveDateKey == yesterdayKey) {
      _currentStreak++;
    } else {
      _currentStreak = 1;
    }

    _activeDateKeys.add(targetKey);
    _lastActiveDateKey = targetKey;
    if (_currentStreak > _longestStreak) {
      _longestStreak = _currentStreak;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentKey, _currentStreak);
    await prefs.setInt(_longestKey, _longestStreak);
    await prefs.setString(_lastActiveKey, targetKey);
    await prefs.setStringList(_activeDatesKey, _activeDateKeys.toList());
    notifyListeners();
  }
}
