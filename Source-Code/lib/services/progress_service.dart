import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents activity logged for a single calendar day.
class DailyActivityEntry {
  const DailyActivityEntry({
    required this.dateKey,
    required this.dayLabel,
    required this.count,
    required this.isToday,
  });

  final String dateKey;
  final String dayLabel;
  final int count;
  final bool isToday;
}

/// Tracks learned words, completed quizzes, accuracy, and daily activity locally.
class ProgressService extends ChangeNotifier {
  ProgressService({DateTime? clockDate}) : _clockDate = clockDate;

  static const _learnedKey = 'lexivo_progress_learned_words';
  static const _quizzesKey = 'lexivo_progress_completed_quizzes';
  static const _totalQuestionsKey = 'lexivo_progress_total_questions';
  static const _totalCorrectKey = 'lexivo_progress_total_correct';
  static const _dailyActivityKey = 'lexivo_progress_daily_activity';

  static const _weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final DateTime? _clockDate;
  final Set<String> _learnedWordIds = {};
  int _completedQuizzes = 0;
  int _totalQuestions = 0;
  int _totalCorrect = 0;
  final Map<String, int> _dailyActivity = {};

  DateTime get today {
    final now = _clockDate ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int get learnedWordsCount => _learnedWordIds.length;
  int get completedQuizzes => _completedQuizzes;
  int get totalQuestions => _totalQuestions;
  int get totalCorrect => _totalCorrect;

  int get accuracyPercent =>
      _totalQuestions == 0 ? 0 : ((_totalCorrect / _totalQuestions) * 100).round();

  int get todayActivityCount => _dailyActivity[formatDate(today)] ?? 0;

  int get totalWeeklyActivity {
    return recentWeekActivity().fold<int>(0, (sum, entry) => sum + entry.count);
  }

  /// Returns the last 7 days of activity ordered oldest → today.
  List<DailyActivityEntry> recentWeekActivity() {
    final todayDate = today;
    return List.generate(7, (index) {
      final date = todayDate.subtract(Duration(days: 6 - index));
      final key = formatDate(date);
      return DailyActivityEntry(
        dateKey: key,
        dayLabel: _weekdayLabels[date.weekday - 1],
        count: _dailyActivity[key] ?? 0,
        isToday: index == 6,
      );
    });
  }

  /// Loads persisted learning metrics from local storage.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final learned = prefs.getStringList(_learnedKey) ?? const [];
    _learnedWordIds
      ..clear()
      ..addAll(learned);

    _completedQuizzes = prefs.getInt(_quizzesKey) ?? 0;
    _totalQuestions = prefs.getInt(_totalQuestionsKey) ?? 0;
    _totalCorrect = prefs.getInt(_totalCorrectKey) ?? 0;

    final rawActivity = prefs.getString(_dailyActivityKey);
    _dailyActivity.clear();
    if (rawActivity != null && rawActivity.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawActivity) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is num) {
            _dailyActivity[key] = value.toInt();
          }
        });
      } catch (_) {
        await prefs.remove(_dailyActivityKey);
      }
    }

    notifyListeners();
  }

  /// Records a word as learned and bumps today's activity count.
  Future<void> recordWordLearned(String wordId) async {
    final isNew = _learnedWordIds.add(wordId);
    if (isNew) {
      final key = formatDate(today);
      _dailyActivity[key] = (_dailyActivity[key] ?? 0) + 1;
      await _persist();
      notifyListeners();
    }
  }

  /// Records a completed quiz attempt and updates cumulative accuracy & daily activity.
  Future<void> recordQuizResult({
    required int correct,
    required int total,
  }) async {
    if (total <= 0) return;
    _completedQuizzes++;
    _totalCorrect += correct;
    _totalQuestions += total;

    final key = formatDate(today);
    _dailyActivity[key] = (_dailyActivity[key] ?? 0) + 1;

    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_learnedKey, _learnedWordIds.toList());
    await prefs.setInt(_quizzesKey, _completedQuizzes);
    await prefs.setInt(_totalQuestionsKey, _totalQuestions);
    await prefs.setInt(_totalCorrectKey, _totalCorrect);
    await prefs.setString(_dailyActivityKey, jsonEncode(_dailyActivity));
  }
}
