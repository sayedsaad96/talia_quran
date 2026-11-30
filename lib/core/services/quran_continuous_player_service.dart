import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/surah_names.dart';
import '../theme/app_colors.dart';
import '../utils/talia_logger.dart';
import 'audio_lifecycle_manager.dart';
import 'quran_background_audio_handler.dart';
import 'quran_reader_media_session.dart';
import 'quran_media_artwork.dart';
import 'quran_media_metadata.dart';
import 'hands_free_media_owner.dart';
import 'quran_audio_service.dart';
import 'reader_repeat_plan.dart';
import 'sleep_timer.dart';
import 'quran_reciter.dart';
import 'quran_reciter_service.dart';
import '../../features/quran/domain/entities/quran_entities.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';

enum PlaybackStatus { idle, loading, playing, paused, error }

enum PlayScope { surah, page, singleAyah }

class ContinuousPlaybackState {
  const ContinuousPlaybackState({
    this.status = PlaybackStatus.idle,
    this.currentAyah,
    this.currentSurahId,
    this.currentAyahNumber,
    this.currentPageNumber,
    this.reciter,
    this.scope = PlayScope.surah,
    this.errorMessage,
    this.hasNext = false,
    this.hasPrevious = false,
    this.repeat = const ReaderRepeatSettings(),
    this.sleepChoice = SleepTimerChoice.off,
    this.isSurahQueue = false,
  });

  final PlaybackStatus status;
  final Ayah? currentAyah;
  final int? currentSurahId;
  final int? currentAyahNumber;
  final int? currentPageNumber;
  final QuranReciter? reciter;
  final PlayScope scope;
  final String? errorMessage;
  final bool hasNext;
  final bool hasPrevious;
  final ReaderRepeatSettings repeat;
  final SleepTimerChoice sleepChoice;

  /// True while a [QuranContinuousPlayerService.playSurahQueue] session (kids
  /// bedtime) owns playback; adult surfaces must not record its position.
  final bool isSurahQueue;

  bool get isIdle => status == PlaybackStatus.idle;
  bool get isLoading => status == PlaybackStatus.loading;
  bool get isPlaying => status == PlaybackStatus.playing;
  bool get isPaused => status == PlaybackStatus.paused;
  bool get isError => status == PlaybackStatus.error;
  bool get hasActiveAudio => isPlaying || isPaused || isLoading;

  String get surahNameAr => SurahNames.nameAr(currentSurahId);
  String get surahNameEn => SurahNames.nameEn(currentSurahId);

  ContinuousPlaybackState copyWith({
    PlaybackStatus? status,
    Ayah? currentAyah,
    int? currentSurahId,
    int? currentAyahNumber,
    int? currentPageNumber,
    QuranReciter? reciter,
    PlayScope? scope,
    String? errorMessage,
    bool? hasNext,
    bool? hasPrevious,
    ReaderRepeatSettings? repeat,
    SleepTimerChoice? sleepChoice,
    bool? isSurahQueue,
  }) {
    return ContinuousPlaybackState(
      status: status ?? this.status,
      currentAyah: currentAyah ?? this.currentAyah,
      currentSurahId: currentSurahId ?? this.currentSurahId,
      currentAyahNumber: currentAyahNumber ?? this.currentAyahNumber,
      currentPageNumber: currentPageNumber ?? this.currentPageNumber,
      reciter: reciter ?? this.reciter,
      scope: scope ?? this.scope,
      errorMessage: errorMessage ?? this.errorMessage,
      hasNext: hasNext ?? this.hasNext,
      hasPrevious: hasPrevious ?? this.hasPrevious,
      repeat: repeat ?? this.repeat,
      sleepChoice: sleepChoice ?? this.sleepChoice,
      isSurahQueue: isSurahQueue ?? this.isSurahQueue,
    );
  }
}

/// Returns the on-device file for an ayah's recitation, or null to stream it.
typedef QuranAyahLocalAudioLookup =
    Future<String?> Function(int surahId, int ayahNumber, QuranReciter reciter);

/// Continuous Quran audio player backed by [just_audio]'s playlist API.
///
/// ### Why setAudioSources (playlist)?
/// The old implementation called `player.stop() → setUrl() → play()` for
/// every ayah transition. Each call blocks for a network round-trip, causing
/// a noticeable pause between every ayah. The new playlist API hands
/// just_audio the entire list upfront so the engine pre-buffers the next
/// item while the current one is still playing — achieving gapless (or
/// near-gapless) playback automatically.
class QuranContinuousPlayerService {
  QuranContinuousPlayerService({
    required this._quranRepository,
    required this._reciterService,
    AudioPlayer? player,
    this._enableBackgroundAudioIntegration = false,
    this._backgroundAudioInitializer,
    QuranMediaMetadata? mediaMetadata,
    QuranMediaArtwork? mediaArtwork,
    this._localAudio,
  }) : _player = player ?? AudioPlayer(),
       _mediaMetadata = mediaMetadata ?? QuranMediaMetadata(),
       _mediaArtwork = mediaArtwork ?? QuranMediaArtwork() {
    _sleepTimer = SleepTimer(
      setVolume: (volume) {
        unawaited(_player.setVolume(volume));
      },
      stop: stop,
    );
    AudioLifecycleManager.instance.register(
      _player,
      shouldPause: () => !_isBackgroundPlaybackEnabled,
    );
    _initPlayerListeners();
    _loadBackgroundPlaybackPreference();
  }

  static const String _prefKeyBackgroundPlayback =
      'quran_background_playback_enabled';
  bool _isBackgroundPlaybackEnabled = true;

  /// Whether Quran recitation continues in the background with notification controls.
  bool get isBackgroundPlaybackEnabled => _isBackgroundPlaybackEnabled;

  /// Updates whether recitation continues in the background.
  Future<void> setBackgroundPlaybackEnabled(bool enabled) async {
    _isBackgroundPlaybackEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKeyBackgroundPlayback, enabled);
    } catch (_) {}
  }

  Future<void> _loadBackgroundPlaybackPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isBackgroundPlaybackEnabled =
          prefs.getBool(_prefKeyBackgroundPlayback) ?? true;
    } catch (_) {}
  }

  static const String _notDownloadedMessage =
      'التلاوة غير محمّلة على جهازك. اتصل بالإنترنت أو حمّل السورة '
      'للاستماع دون اتصال';

  static const String _midPlaybackFailureMessage =
      'انقطعت التلاوة بسبب مشكلة في الاتصال. تحقق من الإنترنت ثم أعد التشغيل';

  /// Retries of one ayah before the player moves on to the next one.
  static const int _maxAyahRetries = 1;

  final QuranRepository _quranRepository;
  final QuranReciterService _reciterService;

  /// Finds on-device recitation files; without it every ayah streams.
  final QuranAyahLocalAudioLookup? _localAudio;
  final bool _enableBackgroundAudioIntegration;
  final AudioPlayer _player;
  final Future<QuranBackgroundAudioHandler?> Function()?
  _backgroundAudioInitializer;
  final _handsFreeOwner = HandsFreeMediaOwner();

  void cancelHandsFreeAcquisition(HandsFreeMediaDelegate delegate) =>
      _handsFreeOwner.cancelPending(delegate);

  Future<HandsFreeMediaLease?> acquireHandsFreeMedia(
    HandsFreeMediaDelegate delegate,
  ) => _handsFreeOwner.acquire(
    delegate,
    stopReader: () async {
      await _stopReader();
      if (_player.playing) throw StateError('Reader did not stop');
    },
    initialize: _ensureBackgroundAudioHandler,
  );

  QuranBackgroundAudioHandler? _backgroundAudioHandler;
  Future<QuranBackgroundAudioHandler?>? _backgroundAudioInitialization;
  final _mediaSession = QuranReaderMediaSession();
  final QuranMediaMetadata _mediaMetadata;
  final QuranMediaArtwork _mediaArtwork;

  void refreshMediaMetadata() {
    if (_handsFreeOwner.isDisposed ||
        _mediaSession.generation != _playbackGeneration) {
      return;
    }
    _mediaSession.replaceItems(_buildMediaItems(_activeReciterOrDefault()));
  }

  bool get canOpenReaderFromNotification =>
      !_handsFreeOwner.isReserved && !_surahQueueMode && state.hasActiveAudio;

  final ValueNotifier<ContinuousPlaybackState> _stateNotifier =
      ValueNotifier<ContinuousPlaybackState>(const ContinuousPlaybackState());

  ValueListenable<ContinuousPlaybackState> get stateNotifier => _stateNotifier;
  ContinuousPlaybackState get state => _stateNotifier.value;

  /// The ayahs of the scope that started playback, without repeats.
  List<Ayah> _baseQueue = [];

  /// [_baseQueue] expanded by [_repeat]; player indexes map into this list.
  List<Ayah> _queue = [];
  ReaderRepeatSettings _repeat = const ReaderRepeatSettings();
  SleepTimerChoice _sleepChoice = SleepTimerChoice.off;

  /// Queue items removed after the surah end while endOfSurah is active.
  List<Ayah> _tail = [];
  Future<void> _sleepOps = Future<void>.value();
  late final SleepTimer _sleepTimer;

  /// Serialized recovery runs: rapid consecutive error events for the same
  /// failure must not interleave.
  Future<void> _errorOps = Future<void>.value();

  /// Retries already spent on the last failed ayah; reset when a different
  /// index fails or a new playlist loads.
  int _lastFailedIndex = -1;
  int _errorRetriesForIndex = 0;
  bool _playerSettingsTouched = false;
  int _currentIndex = -1;
  PlayScope _activeScope = PlayScope.surah;
  int? _activeSurahId;

  /// True while a [playSurahQueue] session owns the player. Its settings never
  /// carry over to the reader, and endOfSurah means the end of the queue.
  bool _surahQueueMode = false;

  /// Claimed by every public play request before its first await, and bumped
  /// by every other playlist load and every [stop]; a request or load that
  /// sees a newer value never touches the session again, so the latest
  /// request always wins.
  int _playbackGeneration = 0;

  StreamSubscription<int?>? _currentIndexSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<PlayerException>? _errorSub;

  // ---------------------------------------------------------------------------
  // Listener setup
  // ---------------------------------------------------------------------------

  void _initPlayerListeners() {
    // Track which item in the playlist is now playing.
    _currentIndexSub = _player.currentIndexStream.listen((index) {
      if (_mediaSession.isLoading || _handsFreeOwner.isDisposed) return;
      if (index != _player.currentIndex) return;
      if (index == null || index < 0 || index >= _queue.length) return;
      if (index == _currentIndex) return;
      _currentIndex = index;
      final ayah = _queue[index];
      _emitState(
        _stateNotifier.value.copyWith(
          currentAyah: ayah,
          currentSurahId: ayah.surahId,
          currentAyahNumber: ayah.numberInSurah,
          currentPageNumber: ayah.page,
          hasNext: _hasNextAyah(),
          hasPrevious: _hasPreviousAyah(),
        ),
      );
    });

    _playerStateSub = _player.playerStateStream.listen((playerState) {
      if (_handsFreeOwner.isDisposed || _mediaSession.isLoading) return;
      switch (playerState.processingState) {
        case ProcessingState.loading:
        case ProcessingState.buffering:
          // After the playlist is loaded and play() was called, just_audio
          // may briefly re-enter buffering between ayahs (gapless pre-buffer)
          // or when the network is slow. In both cases the user already sees
          // content playing — do NOT flip back to a loading spinner.
          // Only show the loading state during the very first cold start
          // (status is explicitly loading and never reached playing yet).
          if (_stateNotifier.value.status != PlaybackStatus.loading) return;
        // Already in loading — keep it; no need to re-emit.
        case ProcessingState.ready:
          // A playlist that finished loading after stop() has no session.
          if (_queue.isEmpty) return;
          _emitState(
            _stateNotifier.value.copyWith(
              status: playerState.playing
                  ? PlaybackStatus.playing
                  : PlaybackStatus.paused,
            ),
          );
        case ProcessingState.completed:
          unawaited(stop());
        case ProcessingState.idle:
          break;
      }
    });

    // just_audio halts on load/buffer errors (maxSkipsOnError defaults to 0)
    // and nothing else listens here: without recovery a single failed fetch
    // kills the rest of the surah and the user must restart it.
    _errorSub = _player.errorStream.listen(_enqueueErrorRecovery);
  }

  /// Serialized: queue edits for quick consecutive errors must not interleave.
  void _enqueueErrorRecovery(PlayerException error) {
    final run = _errorOps.then((_) => _recoverFromPlaybackError(error));
    _errorOps = run.then((_) {}, onError: (Object _) {});
  }

  /// Recovers when the engine fails to load or buffer an ayah mid-playlist
  /// (network drop, HTTP error, missing file): retries the same ayah once,
  /// then continues the surah from the next one, and only surfaces an error
  /// when there is nothing left to continue with.
  Future<void> _recoverFromPlaybackError(PlayerException error) async {
    if (_handsFreeOwner.isDisposed || _handsFreeOwner.isReserved) return;
    // An in-flight load or a cleared session owns the player; this error is
    // from a stale source.
    if (_mediaSession.isLoading || _mediaSession.generation == null) return;
    if (_queue.isEmpty) return;
    final failedIndex =
        (error.index != null &&
            error.index! >= 0 &&
            error.index! < _queue.length)
        ? error.index!
        : _currentIndex;
    if (failedIndex < 0 || failedIndex >= _queue.length) return;
    if (failedIndex != _lastFailedIndex) {
      _lastFailedIndex = failedIndex;
      _errorRetriesForIndex = 0;
    }
    try {
      final ayah = _queue[failedIndex];
      TaliaLogger.w(
        'Quran playback error at surah ${ayah.surahId} ayah '
        '${ayah.numberInSurah}: code ${error.code}, ${error.message}',
        error,
      );
      if (_errorRetriesForIndex < _maxAyahRetries) {
        // Transient failures usually clear on an immediate re-load.
        _errorRetriesForIndex++;
        await _reloadQueueAt(failedIndex);
        return;
      }
      // The ayah is unrecoverable: keep the surah going from the next one.
      final target = nextDistinctIndex<Ayah>(_queue, failedIndex);
      if (target != null) {
        await _reloadQueueAt(target);
        return;
      }
      // End of queue: nothing to continue with — surface the failure instead
      // of dying silently.
      try {
        await _player.pause();
      } catch (_) {}
      _emitState(
        _stateNotifier.value.copyWith(
          status: PlaybackStatus.error,
          errorMessage: _midPlaybackFailureMessage,
        ),
      );
    } catch (e, stack) {
      TaliaLogger.w('Quran playback error recovery failed', e, stack);
      _emitState(
        _stateNotifier.value.copyWith(
          status: PlaybackStatus.error,
          errorMessage: _midPlaybackFailureMessage,
        ),
      );
    }
  }

  /// Re-prepares the current playlist at [index] and resumes playing.
  /// Recovery uses a fresh load instead of seek: after an error the Android
  /// engine is idle, where seek is a no-op, so re-loading is the only way
  /// back into playback.
  Future<void> _reloadQueueAt(int index) async {
    final queue = _queue;
    final generation = _mediaSession.generation;
    final reciter = _activeReciterOrDefault();
    final mediaItems = _buildMediaItems(reciter);
    final sources = await _buildAudioSources(reciter, queue, mediaItems);
    if (!identical(_queue, queue) || _mediaSession.generation != generation) {
      return;
    }
    if (index < 0 || index >= sources.length) return;
    await _player.stop();
    if (!identical(_queue, queue) || _mediaSession.generation != generation) {
      return;
    }
    await _player.setAudioSources(
      sources,
      initialIndex: index,
      initialPosition: Duration.zero,
    );
    if (!identical(_queue, queue) || _mediaSession.generation != generation) {
      return;
    }
    if (_playerSettingsTouched || !_repeat.isDefault || _endOfSurahActive) {
      await _applyPlayerSettings();
    }
    unawaited(_player.play());
    _emitState(_stateNotifier.value.copyWith(status: PlaybackStatus.playing));
  }

  void _emitState(ContinuousPlaybackState newState) {
    if (_handsFreeOwner.isDisposed) return;
    _stateNotifier.value = newState.copyWith(
      repeat: _repeat,
      sleepChoice: _sleepChoice,
      isSurahQueue: _surahQueueMode,
    );
    if (_mediaSession.generation == _playbackGeneration) {
      _mediaSession.updateIndex(
        _currentIndex,
        hasNext: newState.hasNext,
        hasPrevious: newState.hasPrevious,
      );
    }
  }

  int get _perAyah => _repeat.perAyah.clamp(1, 10);

  bool get _hasRepeats => _perAyah > 1 || _repeat.rangeTimes > 1;

  void _setQueueFromBase(List<Ayah> base) {
    _baseQueue = List<Ayah>.from(base);
    _queue = expandRepeatQueue<Ayah>(_baseQueue, _repeat);
  }

  bool get _endOfSurahActive => _sleepChoice == SleepTimerChoice.endOfSurah;

  LoopMode get _loopMode => _repeat.rangeTimes == 0 && !_endOfSurahActive
      ? LoopMode.all
      : LoopMode.off;

  /// Index of the last item of the contiguous run of [surahId] that contains
  /// [from] in [_queue].
  int _lastIndexOfSurahRun(int from, int surahId) {
    var last = from;
    while (last + 1 < _queue.length && _queue[last + 1].surahId == surahId) {
      last++;
    }
    return last;
  }

  /// Last index endOfSurah may play when anchored at [from]: the end of the
  /// current surah run within the current repeat pass, or the end of the
  /// whole queue in [playSurahQueue].
  int _endOfSurahLastIndex(int from) {
    if (_surahQueueMode) return _queue.length - 1;
    final runEnd = _lastIndexOfSurahRun(from, _queue[from].surahId);
    final passEnd = passEndIndexOf(from, _baseQueue.length, _repeat);
    return passEnd < runEnd ? passEnd : runEnd;
  }

  /// Resets reader settings when [applyReaderSettings] is false, or when a
  /// [playSurahQueue] session's settings would otherwise leak into this one.
  Future<bool> _prepareSession(bool applyReaderSettings) async {
    final leavingQueue = _surahQueueMode;
    _surahQueueMode = false;
    if (applyReaderSettings && !leavingQueue) return false;
    return _resetReaderSettings();
  }

  Future<void> _applyPlayerSettings() async {
    await _player.setLoopMode(_loopMode);
    await _player.setSpeed(_repeat.normalizedSpeed);
  }

  QuranReciter _resolveReciter(QuranReciter? reciter) {
    final active = reciter ?? _reciterService.currentReciter.value;
    active.requireAvailable();
    return active;
  }

  // ---------------------------------------------------------------------------
  // Public playback API
  // ---------------------------------------------------------------------------

  /// Plays an entire Surah starting from [startAyah].
  ///
  /// Repeat, speed and the sleep choice belong to the adult reader. Playback
  /// from any other surface leaves [applyReaderSettings] false, which resets
  /// them to their defaults before loading.
  Future<void> playSurah(
    int surahId, {
    int startAyah = 1,
    QuranReciter? reciter,
    bool applyReaderSettings = false,
  }) async {
    _resolveReciter(reciter);
    if (_handsFreeOwner.isReserved) return;
    final generation = ++_playbackGeneration;
    await _prepareSession(applyReaderSettings);
    if (generation != _playbackGeneration) return;
    final activeReciter = _resolveReciter(reciter);
    _activeScope = PlayScope.surah;
    _activeSurahId = surahId;

    _emitState(
      ContinuousPlaybackState(
        status: PlaybackStatus.loading,
        currentSurahId: surahId,
        currentAyahNumber: startAyah,
        reciter: activeReciter,
        scope: PlayScope.surah,
      ),
    );

    final surahDetailResult = await _quranRepository.getSurahDetail(surahId);
    if (generation != _playbackGeneration) return;
    final surahDetail = surahDetailResult.fold((_) => null, (d) => d);

    if (surahDetail == null || surahDetail.ayahs.isEmpty) {
      _emitState(
        _stateNotifier.value.copyWith(
          status: PlaybackStatus.error,
          errorMessage: 'تعذر تحميل آيات السورة',
        ),
      );
      return;
    }

    _setQueueFromBase(surahDetail.ayahs);
    var startIndex = _baseQueue.indexWhere((a) => a.numberInSurah == startAyah);
    if (startIndex < 0) startIndex = 0;
    startIndex *= _perAyah;

    await _loadPlaylistAndPlay(
      startIndex: startIndex,
      activeReciter: activeReciter,
      generation: generation,
    );
  }

  /// Ayah count of [surahId] from the repository, or null when unavailable.
  Future<int?> surahAyahCount(int surahId) async {
    final result = await _quranRepository.getSurahDetail(surahId);
    return result.fold((_) => null, (d) => d.surah.ayahCount);
  }

  /// Plays ayahs [startAyah]..[endAyah] (inclusive) of [surahId] with the
  /// current repeat settings, through the same queue as [playSurah].
  ///
  /// [endAyah] is clamped to the surah's ayah count. Returns false, leaving
  /// the current session untouched, when the range is invalid (start below 1,
  /// after the last ayah, or after end) or the surah cannot be loaded.
  Future<bool> playAyahRange(
    int surahId,
    int startAyah,
    int endAyah, {
    QuranReciter? reciter,
  }) async {
    _resolveReciter(reciter);
    if (_handsFreeOwner.isReserved) return false;
    final generation = ++_playbackGeneration;
    _mediaSession.retainForGeneration(generation);
    final surahDetailResult = await _quranRepository.getSurahDetail(surahId);
    if (generation != _playbackGeneration) return false;
    final surahDetail = surahDetailResult.fold((_) => null, (d) => d);
    if (surahDetail == null) return false;
    final range = clampAyahRange(
      startAyah,
      endAyah,
      surahDetail.surah.ayahCount,
    );
    if (range == null) return false;
    final ayahs = surahDetail.ayahs
        .where(
          (a) => a.numberInSurah >= range.start && a.numberInSurah <= range.end,
        )
        .toList(growable: false);
    if (ayahs.isEmpty) return false;

    await _prepareSession(true);
    if (generation != _playbackGeneration) return false;
    final activeReciter = _resolveReciter(reciter);
    _activeScope = PlayScope.surah;
    _activeSurahId = surahId;

    _emitState(
      ContinuousPlaybackState(
        status: PlaybackStatus.loading,
        currentSurahId: surahId,
        currentAyahNumber: range.start,
        reciter: activeReciter,
        scope: PlayScope.surah,
      ),
    );

    _setQueueFromBase(ayahs);
    return _loadPlaylistAndPlay(
      startIndex: 0,
      activeReciter: activeReciter,
      generation: generation,
    );
  }

  /// Plays [surahIds] in order (each whole surah), resetting reader repeat and
  /// speed, then applies [sleep]. [SleepTimerChoice.endOfSurah] here means the
  /// end of the LAST surah, i.e. the end of the queue. The session's settings
  /// are never inherited by later reader playback.
  Future<void> playSurahQueue(
    List<int> surahIds, {
    SleepTimerChoice sleep = SleepTimerChoice.off,
  }) async {
    _resolveReciter(null);
    if (_handsFreeOwner.isReserved) return;
    final generation = ++_playbackGeneration;
    await _prepareSession(false);
    if (generation != _playbackGeneration) return;
    _surahQueueMode = true;
    final activeReciter = _resolveReciter(null);
    _activeScope = PlayScope.surah;
    _activeSurahId = null;

    _emitState(
      ContinuousPlaybackState(
        status: PlaybackStatus.loading,
        currentSurahId: surahIds.isEmpty ? null : surahIds.first,
        currentAyahNumber: 1,
        reciter: activeReciter,
        scope: PlayScope.surah,
      ),
    );

    final ayahs = <Ayah>[];
    for (final surahId in surahIds) {
      final result = await _quranRepository.getSurahDetail(surahId);
      final detail = result.fold((_) => null, (d) => d);
      if (detail != null) ayahs.addAll(detail.ayahs);
    }
    // Stopped or superseded while the surahs were loading.
    if (!_surahQueueMode || generation != _playbackGeneration) return;

    if (ayahs.isEmpty) {
      _emitState(
        _stateNotifier.value.copyWith(
          status: PlaybackStatus.error,
          errorMessage: 'تعذر تحميل آيات السورة',
        ),
      );
      return;
    }

    _setQueueFromBase(ayahs);
    final started = await _loadPlaylistAndPlay(
      startIndex: 0,
      activeReciter: activeReciter,
      generation: generation,
    );
    if (!started ||
        generation != _playbackGeneration ||
        !_surahQueueMode ||
        _stateNotifier.value.isError) {
      return;
    }
    if (sleep != SleepTimerChoice.off) await setSleepTimer(sleep);
  }

  /// Plays all ayahs on a Mushaf page [pageNumber] in sequence.
  Future<void> playPage(
    int pageNumber, {
    int startAyahIndex = 0,
    QuranReciter? reciter,
    bool applyReaderSettings = false,
  }) async {
    _resolveReciter(reciter);
    if (_handsFreeOwner.isReserved) return;
    final generation = ++_playbackGeneration;
    await _prepareSession(applyReaderSettings);
    if (generation != _playbackGeneration) return;
    final activeReciter = _resolveReciter(reciter);
    _activeScope = PlayScope.page;
    _activeSurahId = null;

    _emitState(
      ContinuousPlaybackState(
        status: PlaybackStatus.loading,
        currentPageNumber: pageNumber,
        reciter: activeReciter,
        scope: PlayScope.page,
      ),
    );

    final pageDetailResult = await _quranRepository.getQuranPage(pageNumber);
    if (generation != _playbackGeneration) return;
    final pageDetail = pageDetailResult.fold((_) => null, (d) => d);

    if (pageDetail == null || pageDetail.ayahs.isEmpty) {
      _emitState(
        _stateNotifier.value.copyWith(
          status: PlaybackStatus.error,
          errorMessage: 'تعذر تحميل آيات الصفحة',
        ),
      );
      return;
    }

    _setQueueFromBase(pageDetail.ayahs);
    final clampedStart =
        startAyahIndex.clamp(0, _baseQueue.length - 1) * _perAyah;

    await _loadPlaylistAndPlay(
      startIndex: clampedStart,
      activeReciter: activeReciter,
      generation: generation,
    );
  }

  /// Plays a specific ayah.
  ///
  /// When [scope] is [PlayScope.singleAyah], only this ayah is played and
  /// playback stops when it finishes. When [scope] is [PlayScope.surah],
  /// the entire surah is queued starting from this ayah.
  Future<void> playAyah(
    int surahId,
    int ayahNumber, {
    QuranReciter? reciter,
    PlayScope scope = PlayScope.singleAyah,
    bool applyReaderSettings = false,
  }) async {
    _resolveReciter(reciter);
    if (_handsFreeOwner.isReserved) return;
    final generation = ++_playbackGeneration;
    final wasReset = await _prepareSession(applyReaderSettings);
    if (generation != _playbackGeneration) return;
    if (scope == PlayScope.singleAyah) {
      final activeReciter = _resolveReciter(reciter);
      _activeScope = PlayScope.singleAyah;
      _activeSurahId = surahId;

      _emitState(
        ContinuousPlaybackState(
          status: PlaybackStatus.loading,
          currentSurahId: surahId,
          currentAyahNumber: ayahNumber,
          reciter: activeReciter,
          scope: PlayScope.singleAyah,
        ),
      );

      final surahDetailResult = await _quranRepository.getSurahDetail(surahId);
      if (generation != _playbackGeneration) return;
      final surahDetail = surahDetailResult.fold((_) => null, (d) => d);
      if (surahDetail == null) {
        _emitState(
          _stateNotifier.value.copyWith(
            status: PlaybackStatus.error,
            errorMessage: 'تعذر تحميل الآية',
          ),
        );
        return;
      }

      final ayah = surahDetail.ayahs
          .where((a) => a.numberInSurah == ayahNumber)
          .firstOrNull;
      if (ayah == null) {
        _emitState(
          _stateNotifier.value.copyWith(
            status: PlaybackStatus.error,
            errorMessage: 'تعذر تحميل الآية',
          ),
        );
        return;
      }

      _setQueueFromBase([ayah]);
      await _loadPlaylistAndPlay(
        startIndex: 0,
        activeReciter: activeReciter,
        generation: generation,
      );
      return;
    }

    // Surah continuation mode: if same surah is already queued, jump directly.
    if (!wasReset &&
        !_mediaSession.isLoading &&
        _activeScope == PlayScope.surah &&
        _activeSurahId == surahId &&
        _queue.isNotEmpty) {
      final index = _queue.indexWhere((a) => a.numberInSurah == ayahNumber);
      if (index >= 0) {
        _mediaSession.retainForGeneration(generation);
        await _player.seek(Duration.zero, index: index);
        if (generation != _playbackGeneration) return;
        unawaited(_player.play());
        return;
      }
    }
    await playSurah(
      surahId,
      startAyah: ayahNumber,
      reciter: reciter,
      applyReaderSettings: true, // already reset above when it was needed
    );
  }

  // ---------------------------------------------------------------------------
  // Core: build playlist and play gaplessly
  // ---------------------------------------------------------------------------

  /// Resolves audio sources for [_queue] and calls [AudioPlayer.setAudioSources]
  /// so just_audio pre-buffers consecutive items — eliminating inter-ayah gaps.
  ///
  /// Returns false when the load failed or was superseded by a newer load or
  /// a [stop] while it was waiting; such a load never calls play().
  ///
  /// A public play request passes the [generation] it claimed; other reloads
  /// (repeat, reciter) claim a new one here.
  Future<bool> _loadPlaylistAndPlay({
    required int startIndex,
    required QuranReciter activeReciter,
    bool play = true,
    int? generation,
  }) async {
    activeReciter.requireAvailable();
    final claimed = generation ?? ++_playbackGeneration;
    if (claimed != _playbackGeneration) return false;
    return _loadClaimedPlaylist(
      generation: claimed,
      startIndex: startIndex,
      activeReciter: activeReciter,
      play: play,
    );
  }

  Future<bool> _loadClaimedPlaylist({
    required int generation,
    required int startIndex,
    required QuranReciter activeReciter,
    required bool play,
  }) async {
    var startStreams = false;
    try {
      // A new queue always starts complete; endOfSurah re-anchors to the
      // surah of the ayah that starts and cuts the queue after its last item.
      _tail = [];
      if (_endOfSurahActive && startIndex >= 0 && startIndex < _queue.length) {
        final last = _endOfSurahLastIndex(startIndex);
        _tail = _queue.sublist(last + 1);
        _queue = _queue.sublist(0, last + 1);
      }
      final mediaItems = _buildMediaItems(activeReciter);

      if (_queue.isEmpty) {
        _emitState(
          _stateNotifier.value.copyWith(
            status: PlaybackStatus.error,
            errorMessage: 'تعذر تحميل التلاوة',
          ),
        );
        return false;
      }

      _currentIndex = startIndex;
      _lastFailedIndex = -1;
      _errorRetriesForIndex = 0;
      _mediaSession.prepare(
        generation: generation,
        items: mediaItems,
        index: startIndex,
        hasNext: _hasNextAyah(),
        hasPrevious: _hasPreviousAyah(),
      );

      final firstAyah = _queue[startIndex];
      _emitState(
        ContinuousPlaybackState(
          status: PlaybackStatus.loading,
          currentAyah: firstAyah,
          currentSurahId: firstAyah.surahId,
          currentAyahNumber: firstAyah.numberInSurah,
          currentPageNumber: firstAyah.page,
          reciter: activeReciter,
          scope: _activeScope,
          hasNext: _hasNextAyah(),
          hasPrevious: _hasPreviousAyah(),
        ),
      );

      // The file lookups wait until the session is marked loading, so the
      // listeners and the playAyah shortcut never act on the old playlist
      // against the new queue in the meantime.
      final audioSources = await _buildAudioSources(
        activeReciter,
        _queue,
        mediaItems,
      );
      if (await _loadSuperseded(generation)) return false;
      startStreams =
          startIndex >= 0 &&
          startIndex < audioSources.length &&
          (audioSources[startIndex] as UriAudioSource).uri.scheme != 'file';

      await _ensureBackgroundAudioHandler();
      if (await _loadSuperseded(generation)) return false;
      await _player.stop();
      if (await _loadSuperseded(generation)) return false;

      // setAudioSources is the just_audio 0.10+ replacement for
      // ConcatenatingAudioSource — hands the engine a playlist so it can
      // pre-buffer the next item while the current one plays.
      await _player.setAudioSources(
        audioSources,
        initialIndex: startIndex,
        initialPosition: Duration.zero,
      );
      if (await _loadSuperseded(generation)) return false;
      _mediaSession.commit(generation);

      if (_playerSettingsTouched || !_repeat.isDefault || _endOfSurahActive) {
        _playerSettingsTouched = true;
        await _applyPlayerSettings();
      }
      if (await _loadSuperseded(generation)) return false;

      // Call play() and immediately emit playing status.
      // Do NOT rely solely on the playerStateStream here: setAudioSources
      // emits ProcessingState.ready with playing=false BEFORE play() takes
      // effect, which would incorrectly set status to paused and then get
      // stuck when the subsequent buffering event is suppressed.
      if (play) {
        unawaited(_player.play());
        _emitState(
          _stateNotifier.value.copyWith(status: PlaybackStatus.playing),
        );
      } else {
        await _player.pause();
        _emitState(
          _stateNotifier.value.copyWith(status: PlaybackStatus.paused),
        );
      }
      return true;
    } catch (e, stack) {
      TaliaLogger.w('Continuous player failed to load playlist', e, stack);
      if (generation != _playbackGeneration) return false;
      _mediaSession.clear();
      // A first ayah with no local copy that fails to load is almost always
      // a missing connection: say what fixes it.
      _emitState(
        _stateNotifier.value.copyWith(
          status: PlaybackStatus.error,
          errorMessage: startStreams
              ? _notDownloadedMessage
              : 'تعذر تشغيل التلاوة',
        ),
      );
      return false;
    }
  }

  /// True when a newer load or a [stop] happened since [generation] started.
  /// After a stop with nothing newer queued, the half-loaded playlist is
  /// unloaded and the idle state restored (setAudioSources may have reported
  /// ready in the meantime).
  Future<bool> _loadSuperseded(int generation) async {
    if (_handsFreeOwner.isDisposed) return true;
    if (generation == _playbackGeneration) return false;
    if (_queue.isEmpty) {
      try {
        await _player.stop();
      } catch (_) {}
      if (_queue.isEmpty) {
        _emitState(const ContinuousPlaybackState(status: PlaybackStatus.idle));
      }
    }
    return true;
  }

  List<MediaItem> _buildMediaItems(QuranReciter activeReciter) {
    return _mediaMetadata.build(_queue, activeReciter);
  }

  /// Builds the just_audio playlist. Each ayah plays from its downloaded or
  /// cached file when one exists, so downloaded surahs work offline, and
  /// streams otherwise. Metadata is also handed explicitly to the scoped
  /// [QuranBackgroundAudioHandler] for platform media controls.
  ///
  /// [mediaItems] is aligned with [ayahs]. Repeated ayahs are looked up once.
  Future<List<AudioSource>> _buildAudioSources(
    QuranReciter activeReciter,
    List<Ayah> ayahs,
    List<MediaItem> mediaItems,
  ) async {
    final lookups = <(int, int), Future<String?>>{};
    for (final ayah in ayahs) {
      lookups.putIfAbsent((
        ayah.surahId,
        ayah.numberInSurah,
      ), () => _localPath(ayah, activeReciter));
    }
    final keys = lookups.keys.toList();
    final found = await Future.wait(lookups.values);
    final paths = {for (var i = 0; i < keys.length; i++) keys[i]: found[i]};
    final sources = <AudioSource>[];
    for (var i = 0; i < ayahs.length; i++) {
      final ayah = ayahs[i];
      final path = paths[(ayah.surahId, ayah.numberInSurah)];
      sources.add(
        path != null
            ? AudioSource.file(path, tag: mediaItems[i])
            : AudioSource.uri(
                Uri.parse(
                  QuranAudioService.buildUrl(
                    ayah.surahId,
                    ayah.numberInSurah,
                    reciter: activeReciter,
                  ),
                ),
                tag: mediaItems[i],
              ),
      );
    }
    return sources;
  }

  Future<String?> _localPath(Ayah ayah, QuranReciter reciter) async {
    final lookup = _localAudio;
    if (lookup == null) return null;
    try {
      return await lookup(ayah.surahId, ayah.numberInSurah, reciter);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------

  Future<void> nextAyah() async {
    if (_handsFreeOwner.isReserved) return;
    if (_hasRepeats) {
      final target = nextDistinctIndex<Ayah>(_queue, _currentIndex);
      if (target != null) await _player.seek(Duration.zero, index: target);
      return;
    }
    if (_currentIndex + 1 < _queue.length) {
      await _player.seekToNext();
    }
  }

  Future<void> previousAyah() async {
    if (_handsFreeOwner.isReserved) return;
    if (_hasRepeats) {
      final target = previousDistinctIndex<Ayah>(_queue, _currentIndex);
      if (target != null) await _player.seek(Duration.zero, index: target);
      return;
    }
    if (_currentIndex > 0) {
      await _player.seekToPrevious();
    }
  }

  // ---------------------------------------------------------------------------
  // Repeat, speed and sleep timer (session-only, never persisted)
  // ---------------------------------------------------------------------------

  ReaderRepeatSettings get repeatSettings => _repeat;

  SleepTimerChoice get sleepChoice => _sleepChoice;

  /// Applies repeat/speed settings. When the repeat counts change during
  /// playback the queue is rebuilt from the current ayah to the end of the
  /// scope that started playback.
  Future<void> setRepeat(ReaderRepeatSettings settings) async {
    if (_handsFreeOwner.isReserved) return;
    final previous = _repeat;
    if (settings == previous) return;
    _repeat = settings;
    final needsRebuild =
        previous.perAyah != settings.perAyah ||
        previous.rangeTimes != settings.rangeTimes;
    final hasQueue =
        _queue.isNotEmpty &&
        _currentIndex >= 0 &&
        _currentIndex < _queue.length;

    if (!hasQueue) {
      _emitState(_stateNotifier.value);
      return;
    }

    try {
      if (needsRebuild) {
        final current = _queue[_currentIndex];
        var baseIndex = _baseQueue.indexOf(current);
        if (baseIndex < 0) baseIndex = 0;
        final wasPaused = _stateNotifier.value.isPaused;
        // Rebuild the whole range so later passes still start at its first
        // ayah; playback resumes at the current ayah in the first pass.
        _queue = expandRepeatQueue<Ayah>(_baseQueue, _repeat);
        await _loadPlaylistAndPlay(
          startIndex: firstPassIndexOf(baseIndex, _repeat),
          activeReciter: _resolveReciter(_stateNotifier.value.reciter),
          play: !wasPaused,
        );
      } else {
        _playerSettingsTouched = true;
        await _player.setSpeed(_repeat.normalizedSpeed);
        _emitState(_stateNotifier.value);
      }
    } catch (e, stack) {
      TaliaLogger.w('Continuous player setRepeat failed', e, stack);
    }
  }

  /// Starts, replaces or cancels the sleep timer. [SleepTimerChoice.endOfSurah]
  /// stops after the last ayah of the surah playing right now (in a
  /// [playSurahQueue] session: after the last ayah of the queue).
  Future<void> setSleepTimer(SleepTimerChoice choice) {
    // Serialized: queue edits for quick consecutive choices must not interleave.
    final run = _sleepOps.then((_) => _applySleepChoice(choice));
    _sleepOps = run.then((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _applySleepChoice(SleepTimerChoice choice) async {
    final wasEndOfSurah = _endOfSurahActive;
    _sleepTimer.cancel();
    switch (choice) {
      case SleepTimerChoice.off:
        break;
      case SleepTimerChoice.min15:
        _sleepTimer.start(const Duration(minutes: 15));
      case SleepTimerChoice.min30:
        _sleepTimer.start(const Duration(minutes: 30));
      case SleepTimerChoice.min60:
        _sleepTimer.start(const Duration(minutes: 60));
      case SleepTimerChoice.endOfSurah:
        break;
    }
    final hasQueue =
        _queue.isNotEmpty &&
        _currentIndex >= 0 &&
        _currentIndex < _queue.length;
    if (choice == SleepTimerChoice.endOfSurah && !hasQueue) {
      choice = SleepTimerChoice.off;
    }
    _sleepChoice = choice;
    try {
      if (choice == SleepTimerChoice.endOfSurah && !wasEndOfSurah) {
        await _truncateAtSurahEnd();
      } else if (choice != SleepTimerChoice.endOfSurah && wasEndOfSurah) {
        await _restoreTail();
      }
    } catch (e, stack) {
      TaliaLogger.w(
        'Continuous player sleep timer queue update failed',
        e,
        stack,
      );
    }
    _emitState(_stateNotifier.value);
  }

  /// Cuts the playlist after the last item of the surah playing now, so the
  /// player completes exactly at the surah end (no next-surah ayah starts).
  /// The queue is cut before the first await and rolled back on failure.
  Future<void> _truncateAtSurahEnd() async {
    final last = _endOfSurahLastIndex(_currentIndex);
    final loopWasAll = _repeat.rangeTimes == 0;
    var loopSet = false;
    if (last + 1 < _queue.length) {
      final previousQueue = _queue;
      final previousTail = _tail;
      _tail = _queue.sublist(last + 1);
      _queue = _queue.sublist(0, last + 1);
      try {
        // Loop off first: with LoopMode.all the last item could wrap to
        // index 0 while the tail is being removed.
        if (loopWasAll) {
          _playerSettingsTouched = true;
          await _player.setLoopMode(LoopMode.off);
          loopSet = true;
        }
        await _player.removeAudioSourceRange(last + 1, previousQueue.length);
      } catch (_) {
        _queue = previousQueue;
        _tail = previousTail;
        if (loopWasAll) {
          try {
            await _player.setLoopMode(LoopMode.all);
          } catch (_) {}
        }
        rethrow;
      }
      _mediaSession.replaceItems(_buildMediaItems(_activeReciterOrDefault()));
    }
    if (loopWasAll && !loopSet) {
      _playerSettingsTouched = true;
      await _player.setLoopMode(LoopMode.off);
    }
    _emitState(
      _stateNotifier.value.copyWith(
        hasNext: _hasNextAyah(),
        hasPrevious: _hasPreviousAyah(),
      ),
    );
  }

  Future<void> _restoreTail() async {
    if (_tail.isNotEmpty) {
      final reciter = _activeReciterOrDefault();
      final previousQueue = _queue;
      final previousTail = _tail;
      final offset = previousQueue.length;
      final restored = [...previousQueue, ...previousTail];
      final items = _mediaMetadata.build(restored, reciter);
      // Resolve the files before touching the queue. A load or stop during
      // the lookups replaces the queue; the old tail then no longer applies.
      final sources = await _buildAudioSources(
        reciter,
        previousTail,
        items.sublist(offset),
      );
      if (!identical(_queue, previousQueue) ||
          !identical(_tail, previousTail)) {
        return;
      }
      _queue = restored;
      _tail = [];
      try {
        await _player.addAudioSources(sources);
        _mediaSession.replaceItems(items);
      } catch (_) {
        _queue = previousQueue;
        _tail = previousTail;
        rethrow;
      }
    }
    if (_repeat.rangeTimes == 0) {
      await _player.setLoopMode(LoopMode.all);
    }
    _emitState(
      _stateNotifier.value.copyWith(
        hasNext: _hasNextAyah(),
        hasPrevious: _hasPreviousAyah(),
      ),
    );
  }

  QuranReciter _activeReciterOrDefault() =>
      _resolveReciter(_stateNotifier.value.reciter);

  /// Returns repeat, speed, loop and the sleep choice to their defaults when a
  /// non-reader surface starts playback. Returns false (and does nothing)
  /// while nothing was changed.
  Future<bool> _resetReaderSettings() async {
    if (_repeat.isDefault &&
        _sleepChoice == SleepTimerChoice.off &&
        !_playerSettingsTouched) {
      return false;
    }
    _resetSession();
    if (_playerSettingsTouched) {
      _playerSettingsTouched = false;
      try {
        await _player.setLoopMode(LoopMode.off);
        await _player.setSpeed(1.0);
      } catch (_) {}
    }
    return true;
  }

  void _resetSession() {
    _sleepTimer.cancel();
    _sleepChoice = SleepTimerChoice.off;
    _tail = [];
    _repeat = const ReaderRepeatSettings();
    _baseQueue = [];
  }

  // ---------------------------------------------------------------------------
  // Playback control
  // ---------------------------------------------------------------------------

  Future<void> pause() async {
    if (_handsFreeOwner.isReserved) return;
    try {
      await _player.pause();
      _emitState(_stateNotifier.value.copyWith(status: PlaybackStatus.paused));
    } catch (e, stack) {
      TaliaLogger.w('Continuous player pause failed', e, stack);
    }
  }

  Future<void> resume() async {
    if (_handsFreeOwner.isReserved) return;
    try {
      unawaited(_player.play());
      _emitState(_stateNotifier.value.copyWith(status: PlaybackStatus.playing));
    } catch (e, stack) {
      TaliaLogger.w('Continuous player resume failed', e, stack);
    }
  }

  Future<void> togglePlayPause() async {
    if (_handsFreeOwner.isReserved) return;
    final currentStatus = _stateNotifier.value.status;
    switch (currentStatus) {
      case PlaybackStatus.playing:
        await pause();
      case PlaybackStatus.paused:
        await resume();
      case PlaybackStatus.loading:
        await stop();
      case PlaybackStatus.error:
        await stop();
      case PlaybackStatus.idle:
        break;
    }
  }

  /// Ends the session. Its sleep timer and settings end at once; the rest is
  /// cleared after the player stops, unless a play request started meanwhile
  /// (that request owns the session now and keeps its state).
  Future<void> stop() async {
    if (_handsFreeOwner.isDisposed) return;
    _handsFreeOwner.interrupt();
    await _stopReader();
  }

  Future<void> _stopReader() async {
    final generation = ++_playbackGeneration;
    _mediaSession.clear();
    _resetSession();
    try {
      await _player.stop();
      if (generation != _playbackGeneration) return;
      if (_playerSettingsTouched) {
        _playerSettingsTouched = false;
        await _player.setLoopMode(LoopMode.off);
        await _player.setSpeed(1.0);
      }
    } catch (_) {}
    if (generation != _playbackGeneration) return;
    _resetSession();
    _surahQueueMode = false;
    _queue = [];
    _currentIndex = -1;
    _emitState(const ContinuousPlaybackState(status: PlaybackStatus.idle));
  }

  Future<void> seek(Duration position) async {
    if (!_handsFreeOwner.isReserved) await _player.seek(position);
  }

  Future<void> changeReciter(QuranReciter reciter) async {
    reciter.requireAvailable();
    if (_handsFreeOwner.isReserved) return;
    if (_stateNotifier.value.reciter == reciter) return;
    _emitState(_stateNotifier.value.copyWith(reciter: reciter));
    if (_stateNotifier.value.hasActiveAudio && _currentIndex >= 0) {
      // Rejoin an endOfSurah tail first; the reload cuts it again.
      if (_tail.isNotEmpty) {
        _queue = [..._queue, ..._tail];
        _tail = [];
      }
      await _loadPlaylistAndPlay(
        startIndex: _currentIndex,
        activeReciter: reciter,
        play: !_stateNotifier.value.isPaused,
      );
    }
  }

  void dispose() {
    if (_handsFreeOwner.isDisposed) return;
    ++_playbackGeneration;
    _mediaSession.clear();
    _handsFreeOwner.dispose();
    AudioLifecycleManager.instance.unregister(_player);
    if (_sleepChoice != SleepTimerChoice.off) _sleepTimer.cancel();
    _currentIndexSub?.cancel();
    _playerStateSub?.cancel();
    _errorSub?.cancel();
    unawaited(_backgroundAudioHandler?.disposeHandler());
    unawaited(_player.dispose());
    _stateNotifier.dispose();
  }

  Future<QuranBackgroundAudioHandler?> _ensureBackgroundAudioHandler() {
    if (!_enableBackgroundAudioIntegration) {
      return Future<QuranBackgroundAudioHandler?>.value(null);
    }
    if (_backgroundAudioHandler != null) {
      return Future.value(_backgroundAudioHandler);
    }
    // The init future is cached un-timed so a slow AudioService.init still
    // attaches its handler later; each caller only bounds its own wait.
    final init = _backgroundAudioInitialization ??=
        (_backgroundAudioInitializer ?? _initializeBackgroundAudio)().then((
          handler,
        ) async {
          if (_handsFreeOwner.isDisposed) {
            _backgroundAudioHandler = null;
            await handler?.disposeHandler();
            return null;
          }
          _backgroundAudioHandler = handler;
          if (handler != null) _mediaSession.attach(handler);
          return handler;
        });
    return init.timeout(const Duration(seconds: 5), onTimeout: () => null);
  }

  Future<QuranBackgroundAudioHandler?> _initializeBackgroundAudio() async {
    try {
      _mediaMetadata.artworkUri = await _mediaArtwork.load();
      if (_handsFreeOwner.isDisposed) return null;
      refreshMediaMetadata();
      final handler = await AudioService.init<QuranBackgroundAudioHandler>(
        builder: () => QuranBackgroundAudioHandler(
          player: _player,
          onPlay: resume,
          onPause: pause,
          onStop: stop,
          onNext: nextAyah,
          onPrevious: previousAyah,
          onSeek: seek,
        ),
        config: AudioServiceConfig(
          androidNotificationChannelId: 'com.talia.quran.channel.audio',
          androidNotificationChannelName: _mediaMetadata.channelName,
          androidNotificationChannelDescription:
              _mediaMetadata.channelDescription,
          notificationColor: AppColors.gold,
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
          androidNotificationIcon: 'drawable/ic_notification',
          artDownscaleWidth: 512,
          artDownscaleHeight: 512,
        ),
      );
      return handler;
    } catch (error, stack) {
      TaliaLogger.w(
        'Failed to initialize scoped Quran background audio',
        error,
        stack,
      );
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  bool _hasNextAyah() {
    if (_activeScope == PlayScope.singleAyah || _currentIndex < 0) return false;
    if (_hasRepeats) {
      return nextDistinctIndex<Ayah>(_queue, _currentIndex) != null;
    }
    return _currentIndex < _queue.length - 1;
  }

  bool _hasPreviousAyah() {
    if (_activeScope == PlayScope.singleAyah || _currentIndex <= 0) {
      return false;
    }
    if (_hasRepeats) {
      return previousDistinctIndex<Ayah>(_queue, _currentIndex) != null;
    }
    return true;
  }
}
