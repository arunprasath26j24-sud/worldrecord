import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';

enum PlaybackStatus { idle, playing, paused }

/// Manages real device Text-to-Speech (TTS) pronunciation playback
/// with play, pause, resume, stop, and progress feedback.
class PronunciationService extends ChangeNotifier {
  PronunciationService({
    this.playbackDuration = const Duration(milliseconds: 2200),
    this.tickInterval = const Duration(milliseconds: 80),
    bool enableTts = true,
  }) : _enableTts = enableTts;

  final Duration playbackDuration;
  final Duration tickInterval;
  final bool _enableTts;

  FlutterTts? _tts;
  bool _ttsInitialized = false;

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

  Future<FlutterTts?> _ensureTts() async {
    if (!_enableTts) return null;
    if (_ttsInitialized) return _tts;
    _ttsInitialized = true;

    try {
      final tts = FlutterTts();
      await tts.setLanguage('en-US');
      await tts.setSpeechRate(0.45);
      await tts.setPitch(1.0);
      await tts.setVolume(1.0);

      tts.setStartHandler(() {
        if (_activeWord != null) {
          _status = PlaybackStatus.playing;
          notifyListeners();
        }
      });

      tts.setCompletionHandler(() {
        _timer?.cancel();
        _progress = 0.0;
        _status = PlaybackStatus.idle;
        _activeWord = null;
        notifyListeners();
      });

      tts.setCancelHandler(() {
        _timer?.cancel();
        _progress = 0.0;
        _status = PlaybackStatus.idle;
        _activeWord = null;
        notifyListeners();
      });

      tts.setPauseHandler(() {
        _timer?.cancel();
        _status = PlaybackStatus.paused;
        notifyListeners();
      });

      tts.setContinueHandler(() {
        _status = PlaybackStatus.playing;
        _startTicker();
        notifyListeners();
      });

      tts.setErrorHandler((_) {
        _timer?.cancel();
        _progress = 0.0;
        _status = PlaybackStatus.idle;
        _activeWord = null;
        notifyListeners();
      });

      _tts = tts;
    } catch (_) {
      // Gracefully fall back to timer-only state (e.g. headless widget tests).
      _tts = null;
    }
    return _tts;
  }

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

  /// Starts speaking pronunciation for [word] using device TTS.
  void play(WordEntry word) {
    _timer?.cancel();
    _activeWord = word;
    _progress = 0.0;
    _status = PlaybackStatus.playing;
    notifyListeners();
    _startTicker();

    unawaited(_speakWord(word.term));
  }

  Future<void> _speakWord(String term) async {
    try {
      final tts = await _ensureTts();
      if (tts == null) return;
      await tts.stop();
      await tts.speak(term);
    } catch (_) {
      // Keep UI responsive even if platform TTS throws in tests/unsupported devices.
    }
  }

  /// Pauses the active pronunciation playback.
  void pause() {
    if (_status != PlaybackStatus.playing) return;
    _timer?.cancel();
    _status = PlaybackStatus.paused;
    notifyListeners();

    unawaited(_pauseTts());
  }

  Future<void> _pauseTts() async {
    try {
      await _tts?.pause();
    } catch (_) {}
  }

  /// Resumes the paused pronunciation playback.
  void resume() {
    final word = _activeWord;
    if (_status != PlaybackStatus.paused || word == null) return;
    _status = PlaybackStatus.playing;
    notifyListeners();
    _startTicker();

    // Android TTS engines vary on pause/resume support; re-speak if needed.
    unawaited(_speakWord(word.term));
  }

  /// Stops playback and resets progress to idle.
  void stop() {
    _timer?.cancel();
    _status = PlaybackStatus.idle;
    _progress = 0.0;
    _activeWord = null;
    notifyListeners();

    unawaited(_stopTts());
  }

  Future<void> _stopTts() async {
    try {
      await _tts?.stop();
    } catch (_) {}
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
    unawaited(_stopTts());
    super.dispose();
  }
}
