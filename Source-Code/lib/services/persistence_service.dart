import 'package:shared_preferences/shared_preferences.dart';

import 'achievement_service.dart';
import 'auth_service.dart';
import 'bookmark_service.dart';
import 'daily_challenge_service.dart';
import 'history_service.dart';
import 'progress_service.dart';
import 'settings_service.dart';
import 'storage_service.dart';
import 'streak_service.dart';

/// Centralized coordinator that restores all offline-first local stores on app startup.
class PersistenceService {
  const PersistenceService._();

  /// Loads every persisted service in parallel so data survives app restarts.
  static Future<bool> loadAll({
    required SettingsService settingsService,
    required AuthService authService,
    required BookmarkService bookmarkService,
    required DailyChallengeService dailyChallengeService,
    required ProgressService progressService,
    required HistoryService historyService,
    required StreakService streakService,
    required AchievementService achievementService,
    bool checkOnboarding = true,
  }) async {
    final results = await Future.wait<Object?>([
      checkOnboarding
          ? StorageService.hasCompletedOnboarding()
          : Future<bool>.value(true),
      settingsService.load(),
      authService.restoreSession(),
      bookmarkService.loadBookmarks(),
      dailyChallengeService.load(),
      progressService.load(),
      historyService.load(),
      streakService.load(),
      achievementService.load(),
    ]);

    return (results.first as bool?) ?? false;
  }

  /// Clears all Lexivo persisted keys from local storage.
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final lexivoKeys = prefs
        .getKeys()
        .where((key) => key.startsWith('lexivo_'))
        .toList();
    for (final key in lexivoKeys) {
      await prefs.remove(key);
    }
  }
}
