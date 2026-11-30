import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talia_quran/core/error/app_failure.dart';
import 'package:talia_quran/core/services/quran_continuous_player_service.dart';
import 'package:talia_quran/core/services/quran_reciter.dart';
import 'package:talia_quran/core/services/quran_reciter_service.dart';
import 'package:talia_quran/features/quran/domain/entities/quran_entities.dart';
import 'package:talia_quran/features/quran/domain/repositories/quran_repository.dart';

// ---------------------------------------------------------------------------
// Controlled AudioPlayer mock
// ---------------------------------------------------------------------------
/// A test double for [AudioPlayer] that uses just_audio's playlist API
/// (setAudioSources / currentIndexStream / playerStateStream).
class ControlledAudioPlayer extends Mock implements AudioPlayer {
  final _playerStateController = StreamController<PlayerState>.broadcast(
    sync: true,
  );
  final _currentIndexController = StreamController<int?>.broadcast(sync: true);
  final _errorController = StreamController<PlayerException>.broadcast(
    sync: true,
  );

  int _currentIndex = 0;
  int _playCallCount = 0;

  /// initialIndex of every setAudioSources call, for recovery assertions.
  final loadCalls = <int?>[];

  /// Exposed so tests can assert how many times play() was called.
  int get playCallCount => _playCallCount;

  /// Simulates the engine finishing the current track and moving to the next.
  void finishCurrentTrack() {
    _playerStateController.add(PlayerState(true, ProcessingState.completed));
  }

  /// Simulates the engine failing to load or buffer the current item
  /// (network drop, HTTP error), like just_audio's errorStream.
  void emitLoadError({int code = 404, String message = 'Not Found'}) {
    _errorController.add(PlayerException(code, message, _currentIndex));
  }

  /// Lets queued microtasks (error recovery chain) run to completion.
  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> closeControllers() async {
    await stop();
    await _playerStateController.close();
    await _currentIndexController.close();
    await _errorController.close();
  }

  /// Simulates the engine advancing to [index] (e.g., gapless transition).
  void advanceToIndex(int index) {
    _currentIndex = index;
    _currentIndexController.add(index);
    _playerStateController.add(PlayerState(true, ProcessingState.ready));
  }

  // ── AudioPlayer overrides ──────────────────────────────────────────────────

  @override
  Stream<PlayerState> get playerStateStream => _playerStateController.stream;

  @override
  Stream<int?> get currentIndexStream => _currentIndexController.stream;

  @override
  Stream<PlayerException> get errorStream => _errorController.stream;

  @override
  int? get currentIndex => _currentIndex;

  @override
  Duration? get duration => null;

  @override
  Future<void> play() async {
    _playCallCount++;
    _playerStateController.add(PlayerState(true, ProcessingState.ready));
  }

  @override
  Future<void> pause() async {
    _playerStateController.add(PlayerState(false, ProcessingState.ready));
  }

  @override
  Future<void> stop() async {
    _playerStateController.add(PlayerState(false, ProcessingState.idle));
  }

  @override
  Future<Duration?> setAudioSources(
    List<AudioSource> sources, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
    ShuffleOrder? shuffleOrder,
  }) async {
    _currentIndex = initialIndex ?? 0;
    loadCalls.add(initialIndex);
    // Emit buffering → ready to simulate engine startup.
    _playerStateController.add(PlayerState(false, ProcessingState.buffering));
    _playerStateController.add(PlayerState(false, ProcessingState.ready));
    _currentIndexController.add(_currentIndex);
    return const Duration(seconds: 1);
  }

  @override
  Future<void> seekToNext() async {
    advanceToIndex(_currentIndex + 1);
  }

  @override
  Future<void> seekToPrevious() async {
    if (_currentIndex > 0) advanceToIndex(_currentIndex - 1);
  }

  @override
  Future<void> seek(Duration? position, {int? index}) async {
    if (index != null) advanceToIndex(index);
  }

  @override
  Future<void> dispose() => stop();
}

// ---------------------------------------------------------------------------
// Fake repository
// ---------------------------------------------------------------------------
class FakeQuranRepository implements QuranRepository {
  final Map<int, SurahDetail> surahDetails = {
    1: const SurahDetail(
      surah: Surah(
        id: 1,
        nameAr: 'الفاتحة',
        nameEn: 'Al-Fatihah',
        type: 'meccan',
        ayahCount: 7,
        juz: 1,
        page: 1,
      ),
      ayahs: [
        Ayah(
          number: 1,
          surahId: 1,
          text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          numberInSurah: 1,
          juz: 1,
          page: 1,
        ),
        Ayah(
          number: 2,
          surahId: 1,
          text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          numberInSurah: 2,
          juz: 1,
          page: 1,
        ),
      ],
    ),
  };

  final Map<int, QuranPageDetail> pageDetails = {
    1: const QuranPageDetail(
      pageNumber: 1,
      surahs: [
        Surah(
          id: 1,
          nameAr: 'الفاتحة',
          nameEn: 'Al-Fatihah',
          type: 'meccan',
          ayahCount: 7,
          juz: 1,
          page: 1,
        ),
      ],
      ayahs: [
        Ayah(
          number: 1,
          surahId: 1,
          text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          numberInSurah: 1,
          juz: 1,
          page: 1,
        ),
        Ayah(
          number: 2,
          surahId: 1,
          text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          numberInSurah: 2,
          juz: 1,
          page: 1,
        ),
      ],
    ),
  };

  @override
  Future<Either<Failure, List<Surah>>> getSurahs() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, SurahDetail>> getSurahDetail(int surahId) async {
    final detail = surahDetails[surahId];
    if (detail != null) return Right(detail);
    return const Left(NotFoundFailure());
  }

  @override
  Future<Either<Failure, QuranPageDetail>> getQuranPage(int pageNumber) async {
    final detail = pageDetails[pageNumber];
    if (detail != null) return Right(detail);
    return const Left(NotFoundFailure());
  }

  @override
  Future<Either<Failure, List<Ayah>>> searchAyahs(String query) async =>
      const Right([]);

  @override
  Future<Either<Failure, List<Surah>>> searchSurahs(String query) async =>
      const Right([]);
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late QuranContinuousPlayerService service;
  late FakeQuranRepository repository;
  late QuranReciterService reciterService;
  late ControlledAudioPlayer audioPlayer;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    reciterService = QuranReciterService(prefs);
    repository = FakeQuranRepository();
    audioPlayer = ControlledAudioPlayer();

    service = QuranContinuousPlayerService(
      quranRepository: repository,
      reciterService: reciterService,
      player: audioPlayer,
    );
  });

  tearDown(() async {
    service.dispose();
    await audioPlayer.closeControllers();
  });

  test('initial state is idle', () {
    expect(service.state.status, PlaybackStatus.idle);
    expect(service.state.isIdle, isTrue);
    expect(service.state.hasActiveAudio, isFalse);
  });

  test('playSurah emits error on non-existent surah', () async {
    await service.playSurah(999);
    expect(service.state.status, PlaybackStatus.error);
    expect(service.state.errorMessage, isNotNull);
  });

  test('playSurah loads playlist and starts playing', () async {
    await service.playSurah(1);

    expect(service.state.currentSurahId, 1);
    expect(service.state.currentAyahNumber, 1);
    expect(audioPlayer.playCallCount, greaterThanOrEqualTo(1));
  });

  test(
    'surah playback advances automatically when engine emits next index',
    () async {
      await service.playSurah(1);
      expect(service.state.currentAyahNumber, 1);

      // Simulate just_audio's gapless advance to the next item.
      audioPlayer.advanceToIndex(1);
      await Future<void>.delayed(Duration.zero);

      expect(service.state.currentAyahNumber, 2);
      expect(service.state.scope, PlayScope.surah);
      expect(service.state.hasNext, isFalse);
    },
  );

  test('surah playback stops after playlist completed signal', () async {
    final stopped = Completer<void>();
    service.stateNotifier.addListener(() {
      if (service.state.isIdle && !stopped.isCompleted) stopped.complete();
    });

    await service.playSurah(1);
    audioPlayer.finishCurrentTrack();
    await stopped.future.timeout(const Duration(seconds: 2));

    expect(service.state.status, PlaybackStatus.idle);
  });

  test('playback error re-loads the same ayah once and resumes', () async {
    await service.playSurah(1);
    expect(service.state.isPlaying, isTrue);
    final loadsBeforeRecovery = audioPlayer.loadCalls.length;

    audioPlayer.emitLoadError();
    await audioPlayer.settle();

    // Recovery re-prepares the playlist at the failing index (seek is a
    // no-op on the idle engine an error leaves behind).
    expect(audioPlayer.loadCalls.last, 0);
    expect(audioPlayer.loadCalls.length, loadsBeforeRecovery + 1);
    expect(service.state.isPlaying, isTrue);
    expect(service.state.isError, isFalse);
  });

  test('second error on the same ayah continues from the next ayah', () async {
    await service.playSurah(1);

    audioPlayer.emitLoadError(); // retry same ayah
    await audioPlayer.settle();
    audioPlayer.emitLoadError(); // fails again → skip to next ayah
    await audioPlayer.settle();

    expect(audioPlayer.loadCalls.last, 1);
    expect(audioPlayer.currentIndex, 1);
    expect(service.state.isPlaying, isTrue);
    expect(service.state.currentAyahNumber, 2);
  });

  test(
    'unrecoverable error on the last ayah surfaces an error message',
    () async {
      await service.playSurah(1, startAyah: 2);
      expect(audioPlayer.currentIndex, 1); // last ayah of the fixture surah

      audioPlayer.emitLoadError(); // retry same ayah
      await audioPlayer.settle();
      audioPlayer.emitLoadError(); // no next ayah → give up
      await audioPlayer.settle();

      expect(service.state.status, PlaybackStatus.error);
      expect(service.state.errorMessage, isNotNull);
    },
  );

  test('playback error without an active session is ignored', () async {
    audioPlayer.emitLoadError();
    await audioPlayer.settle();

    expect(service.state.status, PlaybackStatus.idle);
    expect(audioPlayer.loadCalls, isEmpty);
  });

  test('page playback starts with correct scope and page number', () async {
    await service.playPage(1);

    expect(service.state.scope, PlayScope.page);
    expect(service.state.currentAyahNumber, 1);
    expect(service.state.currentPageNumber, 1);
    expect(service.state.hasNext, isTrue);
  });

  test('page playback advances to next ayah via index stream', () async {
    await service.playPage(1);
    audioPlayer.advanceToIndex(1);
    await Future<void>.delayed(Duration.zero);

    expect(service.state.currentAyahNumber, 2);
    expect(service.state.hasNext, isFalse);
  });

  test('single ayah playback sets singleAyah scope', () async {
    await service.playAyah(1, 1);

    expect(service.state.scope, PlayScope.singleAyah);
    expect(service.state.hasNext, isFalse);
    expect(service.state.hasPrevious, isFalse);
  });

  test('single ayah playback stops on playlist completion', () async {
    final stopped = Completer<void>();
    service.stateNotifier.addListener(() {
      if (service.state.isIdle && !stopped.isCompleted) stopped.complete();
    });

    await service.playAyah(1, 1);
    audioPlayer.finishCurrentTrack();
    await stopped.future.timeout(const Duration(seconds: 2));

    expect(service.state.status, PlaybackStatus.idle);
  });

  test('playPage emits error on non-existent page', () async {
    await service.playPage(999);
    expect(service.state.status, PlaybackStatus.error);
    expect(service.state.errorMessage, isNotNull);
  });

  test('changeReciter updates state reciter', () async {
    const newReciter = QuranReciter.alafasy;
    await service.changeReciter(newReciter);
    expect(service.state.reciter?.id, 'alafasy');
  });

  test('new reciter plays from every public playback entry', () async {
    await service.playSurah(1, reciter: QuranReciter.maher);
    expect(service.state.reciter, QuranReciter.maher);
    expect(service.state.isPlaying, isTrue);
    expect(
      await service.playAyahRange(1, 1, 2, reciter: QuranReciter.maher),
      isTrue,
    );
    expect(service.state.reciter, QuranReciter.maher);
    await service.playPage(1, reciter: QuranReciter.maher);
    expect(service.state.reciter, QuranReciter.maher);
    await service.playAyah(1, 1, reciter: QuranReciter.maher);
    expect(service.state.reciter, QuranReciter.maher);
    await reciterService.setReciter(QuranReciter.maher);
    await service.playSurahQueue([1]);
    expect(service.state.reciter, QuranReciter.maher);
    expect(service.state.isSurahQueue, isTrue);
  });

  test('new reciter switches active and paused playlists', () async {
    await service.playSurah(1);
    await service.changeReciter(QuranReciter.maher);
    expect(service.state.reciter, QuranReciter.maher);
    expect(service.state.isPlaying, isTrue);
    await service.pause();
    final plays = audioPlayer.playCallCount;
    await service.changeReciter(QuranReciter.basfar);
    expect(service.state.reciter, QuranReciter.basfar);
    expect(service.state.isPaused, isTrue);
    expect(audioPlayer.playCallCount, plays);
  });

  test('stop resets state to idle', () async {
    await service.stop();
    expect(service.state.status, PlaybackStatus.idle);
    expect(service.state.isIdle, isTrue);
  });

  test('pause and resume toggle playback status', () async {
    await service.playSurah(1);
    expect(service.state.status, PlaybackStatus.playing);

    await service.pause();
    expect(service.state.status, PlaybackStatus.paused);

    await service.resume();
    expect(service.state.status, PlaybackStatus.playing);
  });

  test('nextAyah seeks player to next index', () async {
    await service.playPage(1); // 2 ayahs, starts at index 0
    await service.nextAyah(); // internally calls seekToNext → advanceToIndex(1)
    // Allow the currentIndexStream event to propagate through the listener.
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(service.state.currentAyahNumber, 2);
  });

  group('offline playback', () {
    late _RecordingAudioPlayer recordingPlayer;
    late QuranContinuousPlayerService offlineService;
    final lookups = <String>[];

    QuranContinuousPlayerService build(QuranAyahLocalAudioLookup lookup) {
      recordingPlayer = _RecordingAudioPlayer();
      return offlineService = QuranContinuousPlayerService(
        quranRepository: repository,
        reciterService: reciterService,
        player: recordingPlayer,
        localAudio: lookup,
      );
    }

    setUp(lookups.clear);

    tearDown(() async {
      offlineService.dispose();
      await recordingPlayer.closeControllers();
    });

    test('downloaded ayahs play from disk and the rest stream', () async {
      build((surahId, ayahNumber, reciter) async {
        lookups.add('$surahId:$ayahNumber:${reciter.id}');
        return ayahNumber == 1 ? '/downloads/001001.mp3' : null;
      });

      await offlineService.playSurah(1);

      final sources = recordingPlayer.lastSources;
      expect(sources, isNotEmpty);
      final first = sources.first as UriAudioSource;
      expect(first.uri.scheme, 'file');
      expect(first.uri.path, endsWith('/downloads/001001.mp3'));
      for (final source in sources.skip(1)) {
        expect((source as UriAudioSource).uri.scheme, 'https');
      }
      expect(lookups, contains('1:1:${QuranReciter.alafasy.id}'));
      expect(offlineService.state.status, PlaybackStatus.playing);
    });

    test('a failing lookup falls back to streaming', () async {
      build((_, _, _) async => throw StateError('cache unavailable'));

      await offlineService.playSurah(1);

      expect(recordingPlayer.lastSources, isNotEmpty);
      for (final source in recordingPlayer.lastSources) {
        expect((source as UriAudioSource).uri.scheme, 'https');
      }
      expect(offlineService.state.status, PlaybackStatus.playing);
    });

    test(
      'a streamed first ayah that fails says it is not downloaded',
      () async {
        build((_, _, _) async => null);
        recordingPlayer.failLoads = true;

        await offlineService.playSurah(1);

        expect(offlineService.state.status, PlaybackStatus.error);
        expect(offlineService.state.errorMessage, contains('غير محمّلة'));
      },
    );

    test('a play-from-ayah tap during the lookups never seeks the old '
        'playlist', () async {
      Completer<void>? gate;
      build((_, _, _) async {
        await gate?.future;
        return null;
      });
      await offlineService.playSurah(1);
      recordingPlayer.seekIndexes.clear();

      gate = Completer<void>();
      final reload = offlineService.playSurah(1);
      await Future<void>.delayed(Duration.zero);
      expect(offlineService.state.status, PlaybackStatus.loading);

      final tap = offlineService.playAyah(1, 2, scope: PlayScope.surah);
      await Future<void>.delayed(Duration.zero);
      gate.complete();
      await reload;
      await tap;

      expect(recordingPlayer.seekIndexes, isEmpty);
      expect(recordingPlayer.lastInitialIndex, 1);
      expect(offlineService.state.currentAyahNumber, 2);
      expect(offlineService.state.status, PlaybackStatus.playing);
    });

    test('a local first ayah that fails keeps the generic error', () async {
      build((_, _, _) async => '/downloads/file.mp3');
      recordingPlayer.failLoads = true;

      await offlineService.playSurah(1);

      expect(offlineService.state.status, PlaybackStatus.error);
      expect(offlineService.state.errorMessage, 'تعذر تشغيل التلاوة');
    });
  });
}

/// Records the playlist it receives and can fail loading like a player
/// with no network.
class _RecordingAudioPlayer extends ControlledAudioPlayer {
  List<AudioSource> lastSources = const [];
  int? lastInitialIndex;
  final seekIndexes = <int>[];
  bool failLoads = false;

  @override
  Future<void> seek(Duration? position, {int? index}) {
    if (index != null) seekIndexes.add(index);
    return super.seek(position, index: index);
  }

  @override
  Future<Duration?> setAudioSources(
    List<AudioSource> sources, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
    ShuffleOrder? shuffleOrder,
  }) {
    lastSources = sources;
    lastInitialIndex = initialIndex;
    if (failLoads) {
      throw PlayerException(0, 'Source error', 0);
    }
    return super.setAudioSources(
      sources,
      preload: preload,
      initialIndex: initialIndex,
      initialPosition: initialPosition,
      shuffleOrder: shuffleOrder,
    );
  }
}
