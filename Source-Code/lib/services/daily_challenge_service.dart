import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/word_entry.dart';

/// Offline-first daily vocabulary challenge state and completion tracking.
class DailyChallengeService extends ChangeNotifier {
  DailyChallengeService({
    this.challengeSize = 3,
    this.library = WordEntry.sampleLibrary,
    DateTime? clockDate,
  }) : _clockDate = clockDate;

  static const _dateKey = 'lexivo_daily_challenge_date';
  static const _completedKey = 'lexivo_daily_challenge_completed_ids';
  static const _streakKey = 'lexivo_daily_challenge_streak';
  static const _lastCompletedDateKey = 'lexivo_daily_challenge_last_done_date';

  final int challengeSize;
  final List<WordEntry> library;
  final DateTime? _clockDate;

  final Set<String> _completedIds = {};
  int _streakDays = 0;

  DateTime get today {
    final now = _clockDate ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String get todayKey => _formatDate(today);

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Deterministically rotates [challengeSize] daily words for [today].
  List<WordEntry> get dailyWords {
    if (library.isEmpty) return const [];
    final count = challengeSize.clamp(1, library.length);
    final daySeed = today.year * 372 + today.month * 31 + today.day;
    final start = daySeed % library.length;

    return List.generate(count, (i) => library[(start + i) % library.length]);
  }

  Set<String> get completedIds => Set.unmodifiable(_completedIds);
  int get streakDays => _streakDays;
  int get totalCount => dailyWords.length;

  int get completedCount {
    final ids = dailyWords.map((w) => w.id).toSet();
    return _completedIds.where(ids.contains).length;
  }

  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  bool get isComplete => totalCount > 0 && completedCount == totalCount;

  bool isWordCompleted(String wordId) => _completedIds.contains(wordId);

  /// Loads today's completion state and streak from local storage.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_dateKey);
    _streakDays = prefs.getInt(_streakKey) ?? 0;

    if (savedDate == todayKey) {
      final stored = prefs.getStringList(_completedKey) ?? const [];
      _completedIds
        ..clear()
        ..addAll(stored);
    } else {
      _completedIds.clear();
      await prefs.setString(_dateKey, todayKey);
      await prefs.setStringList(_completedKey, const []);
    }

    notifyListeners();
  }

  /// Toggles completion status for a word in today's challenge.
  Future<void> toggleWord(String wordId) async {
    final wasComplete = isComplete;
    if (_completedIds.contains(wordId)) {
      _completedIds.remove(wordId);
    } else {
      _completedIds.add(wordId);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, todayKey);
    await prefs.setStringList(_completedKey, _completedIds.toList());

    if (!wasComplete && isComplete) {
      final lastDone = prefs.getString(_lastCompletedDateKey);
      if (lastDone != todayKey) {
        final yesterdayKey = _formatDate(today.subtract(const Duration(days: 1)));
        _streakDays = lastDone == yesterdayKey ? _streakDays + 1 : 1;
        await prefs.setInt(_streakKey, _streakDays);
        await prefs.setString(_lastCompletedDateKey, todayKey);
      }
    }

    notifyListeners();
  }

  /// Clears completion marks for today's challenge so learners can repeat it.
  Future<void> resetToday() async {
    _completedIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, todayKey);
    await prefs.setStringList(_completedKey, const []);
    notifyListeners();
  }
}
