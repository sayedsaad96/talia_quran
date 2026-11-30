import 'dart:async';

import 'package:flutter/foundation.dart'
    show ValueListenable, VoidCallback;

import '../services/audio_resume_store.dart';
import '../services/quran_continuous_player_service.dart';
import '../services/quran_reciter_service.dart';
import '../utils/talia_logger.dart';
import 'home_widget_publisher.dart';
import 'widget_snapshot.dart';

/// Bridges live Quran playback, the reciter choice, and the resume position
/// onto the published home-widget snapshot.
///
/// The player attaches lazily (from the player service factory, never during
/// [configureDependencies]) so constructing the service stays the only path
/// that wakes the audio engine. The reciter attaches eagerly because it is a
/// plain preference service. Every publish is debounced so the
/// loading→playing burst collapses into a single widget redraw.
final class WidgetPlaybackBinder {
  WidgetPlaybackBinder({
    required this.publisher,
    ContinuousPlaybackState? Function()? playerState,
    String? Function()? reciterName,
    AudioResumePosition? Function()? resumePosition,
    this.debounce = const Duration(milliseconds: 300),
  }) : _basePlayerState = playerState,
       // ignore: prefer_initializing_formals
       _reciterName = reciterName,
       // ignore: prefer_initializing_formals
       _resumePosition = resumePosition;

  final HomeWidgetPublisher publisher;
  final Duration debounce;

  /// Constructor-injected state source; [attachPlayer] overrides it with the
  /// live service so detach falls back to whatever was injected (null in
  /// production, a fake in tests).
  final ContinuousPlaybackState? Function()? _basePlayerState;
  final String? Function()? _reciterName;
  final AudioResumePosition? Function()? _resumePosition;

  ContinuousPlaybackState? Function()? _livePlayerState;
  ValueListenable<Object?>? _reciterListenable;
  VoidCallback? _playerListener;
  VoidCallback? _reciterListener;
  Timer? _timer;
  bool _disposed = false;

  /// The playback info the widget should show right now. An active adult
  /// session reports its live ayah; otherwise the widget falls back to the
  /// persisted resume position (kids bedtime queues never own this row).
  WidgetPlaybackInfo? get currentInfo {
    final state = (_livePlayerState ?? _basePlayerState)?.call();
    final reciter = _reciterName?.call();
    if (state != null &&
        !state.isSurahQueue &&
        (state.status == PlaybackStatus.playing ||
            state.status == PlaybackStatus.paused)) {
      return WidgetPlaybackInfo(
        state: state.status == PlaybackStatus.playing
            ? 'playing'
            : 'paused',
        surahId: state.currentSurahId,
        ayahNumber: state.currentAyahNumber,
        reciterName: reciter,
      );
    }
    final resume = _resumePosition?.call();
    if (resume == null && reciter == null) return null;
    return WidgetPlaybackInfo(
      state: 'idle',
      surahId: resume?.surahId,
      ayahNumber: resume?.ayahNumber,
      reciterName: reciter,
    );
  }

  void attachPlayer(QuranContinuousPlayerService player) {
    if (_disposed) return;
    detachPlayer();
    _livePlayerState = () => player.state;
    _playerListener = () => _schedulePublish();
    player.stateNotifier.addListener(_playerListener!);
    _schedulePublish();
  }

  /// Detaches and republishes so the row falls back to the resume display
  /// once the service (and its playback) is gone.
  void detachPlayer() {
    final listener = _playerListener;
    _playerListener = null;
    _livePlayerState = null;
    if (listener != null) _schedulePublish();
  }

  void attachReciter(QuranReciterService service) {
    if (_disposed || identical(_reciterListenable, service.currentReciter)) {
      return;
    }
    detachReciter();
    _reciterListenable = service.currentReciter;
    _reciterListener = () => _schedulePublish();
    service.currentReciter.addListener(_reciterListener!);
  }

  void detachReciter() {
    final listener = _reciterListener;
    final listenable = _reciterListenable;
    if (listener != null && listenable != null) {
      listenable.removeListener(listener);
    }
    _reciterListener = null;
    _reciterListenable = null;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    detachPlayer();
    detachReciter();
  }

  void _schedulePublish() {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(debounce, _publish);
  }

  /// Publishes immediately, bypassing [debounce]. Production uses the
  /// debounced path; tests drive this directly.
  Future<void> publishNow() => _publish();

  Future<void> _publish() async {
    if (_disposed) return;
    try {
      final info = currentInfo;
      await publisher.updatePlayback(
        playbackState: info?.state,
        playbackSurahId: info?.surahId,
        playbackAyahNumber: info?.ayahNumber,
        playbackReciterName: info?.reciterName,
      );
    } catch (error, stack) {
      TaliaLogger.w('Widget playback publish failed', error, stack);
    }
  }
}
