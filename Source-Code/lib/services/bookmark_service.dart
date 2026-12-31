import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/word_entry.dart';

/// App-wide bookmark service for saving and removing favorite vocabulary words.
class BookmarkService extends ChangeNotifier {
  static const _bookmarksKey = 'lexivo_bookmarked_word_ids';

  final Set<String> _savedIds = {};

  Set<String> get savedIds => Set.unmodifiable(_savedIds);
  int get count => _savedIds.length;

  bool isBookmarked(String wordId) => _savedIds.contains(wordId);

  List<WordEntry> savedWords([List<WordEntry> library = WordEntry.sampleLibrary]) {
    return library.where((word) => _savedIds.contains(word.id)).toList();
  }

  /// Loads persisted bookmark IDs from local storage.
  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_bookmarksKey) ?? const [];
    _savedIds
      ..clear()
      ..addAll(stored);
    notifyListeners();
  }

  /// Toggles bookmark state for [wordId]. Returns `true` if now saved.
  Future<bool> toggle(String wordId) async {
    final added = !_savedIds.contains(wordId);
    if (added) {
      _savedIds.add(wordId);
    } else {
      _savedIds.remove(wordId);
    }
    notifyListeners();
    await _persist();
    return added;
  }

  /// Adds [wordId] to bookmarks if not already present.
  Future<void> save(String wordId) async {
    if (_savedIds.add(wordId)) {
      notifyListeners();
      await _persist();
    }
  }

  /// Removes [wordId] from bookmarks if present.
  Future<void> remove(String wordId) async {
    if (_savedIds.remove(wordId)) {
      notifyListeners();
      await _persist();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, _savedIds.toList());
  }
}
