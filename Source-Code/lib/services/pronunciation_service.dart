import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';

enum PlaybackStatus { idle, playing, paused }

/// Manages pronunciation audio playback state with play, pause, resume, and stop controls.
class PronunciationService extends ChangeNotifier {
  PronunciationService({
    this.playbackDuration = const Duration(milliseconds: 2400),
    this.tickInterval = const Duration(milliseconds: 80),
  });

  final Duration playbackDuration;
  final Duration tickInterval;

  PlaybackStatus _status = PlaybackStatus.idle;
  WordEntry? _activeWord;
  double _progress = 0.0;
  Timer? _timer;

  PlaybackStatus get status => _status;
  WordEntry? get activeWord => _activeWord;
  double get progress => _progress;

  bool isPlayingWord(String wordId) =>
      _activeWord?.id == wordId && _status == PlaybackStatus.playing;

  bool isPausedWord(String wordId) =>
      _activeWord?.id == wordId && _status == PlaybackStatus.paused;

  bool isActiveWord(String wordId) => _activeWord?.id == wordId;

  /// Toggles playback for [word]: starts, pauses, or resumes as appropriate.
  void toggle(WordEntry word) {
    if (_activeWord?.id != word.id) {
      play(word);
      return;
    }

    switch (_status) {
      case PlaybackStatus.playing:
        pause();
      case PlaybackStatus.paused:
        resume();
      case PlaybackStatus.idle:
        play(word);
    }
  }

  /// Starts playing pronunciation for [word] from the beginning.
  void play(WordEntry word) {
    _timer?.cancel();
    _activeWord = word;
    _progress = 0.0;
    _status = PlaybackStatus.playing;
    notifyListeners();
    _startTicker();
  }

  /// Pauses the active pronunciation playback.
  void pause() {
    if (_status != PlaybackStatus.playing) return;
    _timer?.cancel();
    _status = PlaybackStatus.paused;
    notifyListeners();
  }

  /// Resumes the paused pronunciation playback.
  void resume() {
    if (_status != PlaybackStatus.paused || _activeWord == null) return;
    _status = PlaybackStatus.playing;
    notifyListeners();
    _startTicker();
  }

  /// Stops playback and resets progress to idle.
  void stop() {
    _timer?.cancel();
    _status = PlaybackStatus.idle;
    _progress = 0.0;
    _activeWord = null;
    notifyListeners();
  }

  void _startTicker() {
    final step = tickInterval.inMilliseconds / playbackDuration.inMilliseconds;
    _timer = Timer.periodic(tickInterval, (timer) {
      _progress += step;
      if (_progress >= 1.0) {
        timer.cancel();
        _progress = 0.0;
        _status = PlaybackStatus.idle;
        _activeWord = null;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
