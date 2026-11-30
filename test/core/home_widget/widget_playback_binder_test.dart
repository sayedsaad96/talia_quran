import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talia_quran/core/home_widget/home_widget_publisher.dart';
import 'package:talia_quran/core/home_widget/widget_playback_binder.dart';
import 'package:talia_quran/core/home_widget/widget_snapshot.dart';
import 'package:talia_quran/core/identity/account_data_barrier.dart';
import 'package:talia_quran/core/identity/record_owner_provider.dart';
import 'package:talia_quran/core/services/audio_resume_store.dart';
import 'package:talia_quran/core/services/quran_continuous_player_service.dart';

class _Owner implements RecordOwnerProvider {
  @override
  String currentOwnerId = 'a';
  @override
  bool get isSignedIn => true;
}

class _Bridge implements HomeWidgetBridge {
  String? value;
  final events = <String>[];
  @override
  Future<void> save(String key, String? json) async {
    value = json;
    events.add(json == null ? 'clear' : 'save');
  }

  @override
  Future<void> requestUpdate() async => events.add('update');

  @override
  Future<void> scheduleUpdates(List<DateTime> times) async {}

  @override
  Future<void> cancelScheduledUpdates() async {}

  @override
  Future<void> setReceiverEnabled(bool enabled) async {}
}

void main() {
  late _Owner owner;
  late _Bridge bridge;
  late AccountDataBarrier barrier;
  late HomeWidgetPublisher publisher;
  late WidgetPlaybackBinder binder;

  late ContinuousPlaybackState playerState;
  AudioResumePosition? resume;
  const reciter = 'مشاري راشد العفاسي';

  setUp(() async {
    playerState = const ContinuousPlaybackState();
    resume = const AudioResumePosition(surahId: 2, ayahNumber: 34);
    SharedPreferences.setMockInitialValues({});
    owner = _Owner();
    bridge = _Bridge();
    barrier = AccountDataBarrier.forPreferences(
      await SharedPreferences.getInstance(),
    )..owner = owner;
    publisher = HomeWidgetPublisher(
      bridge: bridge,
      owner: owner,
      barrier: barrier,
      load: (lease, id) async => const WidgetSnapshot(dueReviewCount: 3),
    );
    await publisher.start();
    // start() clears but does not populate; a full refresh publishes the
    // snapshot the binder then merges live playback onto.
    await publisher.refresh();
    binder = WidgetPlaybackBinder(
      publisher: publisher,
      playerState: () => playerState,
      reciterName: () => reciter,
      resumePosition: () => resume,
    );
    bridge.events.clear();
  });

  tearDown(() async {
    binder.dispose();
    await publisher.dispose();
  });

  Map<String, Object?> payload() =>
      jsonDecode(bridge.value!) as Map<String, Object?>;

  test('idle merges the resume position and the reciter', () async {
    await binder.publishNow();
    expect(payload()['playbackState'], 'idle');
    expect(payload()['playbackSurahId'], 2);
    expect(payload()['playbackAyahNumber'], 34);
    expect(payload()['playbackReciterName'], reciter);
    expect(publisher.latestSnapshot.value?.playbackState, 'idle');
    expect(bridge.events, ['save', 'update']);
  });

  test('a playing session carries the live ayah', () async {
    playerState = const ContinuousPlaybackState(
      status: PlaybackStatus.playing,
      currentSurahId: 18,
      currentAyahNumber: 2,
    );
    await binder.publishNow();
    expect(payload()['playbackState'], 'playing');
    expect(payload()['playbackSurahId'], 18);
    expect(payload()['playbackAyahNumber'], 2);
  });

  test('a paused session reports paused', () async {
    playerState = const ContinuousPlaybackState(
      status: PlaybackStatus.paused,
      currentSurahId: 1,
      currentAyahNumber: 5,
    );
    await binder.publishNow();
    expect(payload()['playbackState'], 'paused');
    expect(payload()['playbackSurahId'], 1);
  });

  test('kids bedtime queues never own the row', () async {
    playerState = const ContinuousPlaybackState(
      status: PlaybackStatus.playing,
      currentSurahId: 115,
      currentAyahNumber: 1,
      isSurahQueue: true,
    );
    await binder.publishNow();
    expect(payload()['playbackState'], 'idle');
    expect(payload()['playbackSurahId'], 2);
  });

  test('an unchanged publish does not rewrite the widget', () async {
    await binder.publishNow();
    bridge.events.clear();
    await binder.publishNow();
    expect(bridge.events, isEmpty);
  });

  test('a cleared snapshot keeps the row unpublished until refresh', () async {
    await publisher.clearForAccountTransition();
    bridge.events.clear();
    await binder.publishNow();
    expect(bridge.events, isEmpty);
  });

  test('a resume without a reciter still publishes the row', () async {
    final bare = WidgetPlaybackBinder(
      publisher: publisher,
      playerState: () => playerState,
      reciterName: () => null,
      resumePosition: () => resume,
    );
    addTearDown(bare.dispose);
    await bare.publishNow();
    expect(payload()['playbackState'], 'idle');
    expect(payload()['playbackSurahId'], 2);
    expect(payload().containsKey('playbackReciterName'), isFalse);
  });

  test('nothing to show at all publishes no playback fields', () async {
    final empty = WidgetPlaybackBinder(
      publisher: publisher,
      playerState: () => playerState,
      reciterName: () => null,
      resumePosition: () => null,
    );
    addTearDown(empty.dispose);
    await empty.publishNow();
    expect(bridge.events, isEmpty);
    expect(publisher.latestSnapshot.value?.playbackState, isNull);
  });
}
