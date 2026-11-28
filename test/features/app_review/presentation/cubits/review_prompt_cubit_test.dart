import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talia_quran/features/app_review/data/datasources/review_local_store.dart';
import 'package:talia_quran/features/app_review/domain/entities/review_prompt_state.dart';
import 'package:talia_quran/features/app_review/domain/repositories/review_repository.dart';
import 'package:talia_quran/features/app_review/domain/services/review_prompt_policy.dart';
import 'package:talia_quran/features/app_review/presentation/cubits/review_prompt_cubit.dart';

class MockReviewRepository extends Mock implements ReviewRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.utc(2026, 11, 28);
  late MockReviewRepository repository;

  setUp(() {
    repository = MockReviewRepository();
    when(() => repository.requestNativeReview()).thenAnswer((_) async {});
    when(() => repository.openStorePage()).thenAnswer((_) async {});
  });

  Future<ReviewPromptCubit> buildCubit({DateTime Function()? clock}) async {
    SharedPreferences.setMockInitialValues({});
    return ReviewPromptCubit(
      store: ReviewLocalStore(await SharedPreferences.getInstance()),
      repository: repository,
      now: clock ?? (() => now),
    );
  }

  test('moments are recorded without asking before engagement', () async {
    final cubit = await buildCubit();
    await cubit.onPositiveMoment();
    await cubit.onPositiveMoment();

    expect(cubit.state.completedMoments, 2);
    expect(cubit.state.requestCount, 0);
    verifyNever(() => repository.requestNativeReview());
    final persisted = cubit.store.state();
    expect(persisted.completedMoments, 2);
  });

  test('the third completion asks for the native sheet and records it', () async {
    final cubit = await buildCubit();
    await cubit.onPositiveMoment();
    await cubit.onPositiveMoment();
    await cubit.onPositiveMoment();

    verify(() => repository.requestNativeReview()).called(1);
    expect(cubit.state.requestCount, 1);
    expect(cubit.state.lastRequestedAt, now);
    final persisted = cubit.store.state();
    expect(persisted.requestCount, 1);
    expect(persisted.lastRequestedAt, now);
  });

  test('the cooldown suppresses an immediate repeat ask', () async {
    var clockNow = now;
    final cubit = await buildCubit(clock: () => clockNow);
    for (var i = 0; i < 3; i++) {
      await cubit.onPositiveMoment();
    }
    clockNow = now.add(const Duration(days: 1));
    await cubit.onPositiveMoment();

    verify(() => repository.requestNativeReview()).called(1);
    expect(cubit.state.completedMoments, 4);
    expect(cubit.state.requestCount, 1);
  });

  test('the lifetime cap stops new asks but moments still count', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ReviewLocalStore(await SharedPreferences.getInstance());
    await store.save(
      ReviewPromptState(
        completedMoments: 5,
        requestCount: ReviewPromptPolicy.maxRequests,
        lastRequestedAt: now.subtract(ReviewPromptPolicy.cooldown),
      ),
    );
    final cubit = ReviewPromptCubit(store: store, repository: repository);
    await cubit.onPositiveMoment();

    verifyNever(() => repository.requestNativeReview());
    expect(cubit.state.completedMoments, 6);
  });

  test('a moment arriving while a request is in flight is ignored', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ReviewLocalStore(await SharedPreferences.getInstance());
    await store.save(const ReviewPromptState(completedMoments: 2));
    final cubit = ReviewPromptCubit(store: store, repository: repository);

    final gate = Completer<void>();
    when(() => repository.requestNativeReview()).thenAnswer((_) => gate.future);
    final first = cubit.onPositiveMoment();
    final second = cubit.onPositiveMoment();
    await second;
    gate.complete();
    await first;

    verify(() => repository.requestNativeReview()).called(1);
    expect(cubit.state.completedMoments, 3);
  });

  test('repository failures never propagate', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ReviewLocalStore(await SharedPreferences.getInstance());
    await store.save(const ReviewPromptState(completedMoments: 2));
    when(() => repository.requestNativeReview()).thenThrow(Exception('x'));
    when(() => repository.openStorePage()).thenThrow(Exception('x'));
    final cubit = ReviewPromptCubit(store: store, repository: repository);

    await cubit.onPositiveMoment();
    expect(cubit.state.requestCount, 1);
    await cubit.rateFromSettings();
    verify(() => repository.openStorePage()).called(1);
  });

  test('rateFromSettings opens the store page directly', () async {
    final cubit = await buildCubit();
    await cubit.rateFromSettings();

    verify(() => repository.openStorePage()).called(1);
    verifyNever(() => repository.requestNativeReview());
  });
}
