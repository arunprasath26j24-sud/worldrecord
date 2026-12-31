import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_history_item.dart';
import '../models/word_entry.dart';

/// Persists studied words and completed learning activities for review in History.
class HistoryService extends ChangeNotifier {
  static const _historyKey = 'lexivo_learning_history';
  static const _maxItems = 100;

  final List<LearningHistoryItem> _items = [];

  List<LearningHistoryItem> get items => List.unmodifiable(_items);

  List<LearningHistoryItem> get studiedWords =>
      _items.where((item) => item.type.isWord).toList();

  List<LearningHistoryItem> get completedActivities =>
      _items.where((item) => !item.type.isWord).toList();

  /// Loads persisted learning history ordered newest first.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    _items.clear();

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _items.addAll(
          decoded.map(
            (e) => LearningHistoryItem.fromJson(
              Map<String, Object?>.from(e as Map),
            ),
          ),
        );
      } catch (_) {
        await prefs.remove(_historyKey);
      }
    }
    notifyListeners();
  }

  /// Logs a word studied by the learner.
  Future<void> recordWordStudied(WordEntry word) async {
    final entry = LearningHistoryItem(
      id: 'word_${word.id}_${DateTime.now().microsecondsSinceEpoch}',
      type: LearningHistoryType.word,
      title: word.term,
      subtitle: '${word.category} • ${word.difficulty.label}',
      timestamp: DateTime.now(),
      wordId: word.id,
    );
    await _addItem(entry);
  }

  /// Logs a completed activity such as a quiz, fill-in-the-blanks, or word match.
  Future<void> recordActivity({
    required LearningHistoryType type,
    required String title,
    required String subtitle,
    String? scoreLabel,
  }) async {
    final entry = LearningHistoryItem(
      id: '${type.name}_${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      title: title,
      subtitle: subtitle,
      timestamp: DateTime.now(),
      scoreLabel: scoreLabel,
    );
    await _addItem(entry);
  }

  /// Removes all saved learning history entries.
  Future<void> clearHistory() async {
    _items.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    notifyListeners();
  }

  Future<void> _addItem(LearningHistoryItem item) async {
    _items.insert(0, item);
    if (_items.length > _maxItems) {
      _items.removeRange(_maxItems, _items.length);
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((e) => e.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
    notifyListeners();
  }
}
