import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/review_local_store.dart';
import '../../domain/entities/review_prompt_state.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/services/review_prompt_policy.dart';

/// Fire-and-forget controller: records positive moments and asks for the
/// native store review sheet when the policy allows. Storage or plugin
/// failures never interrupt the flow that reported the moment.
class ReviewPromptCubit extends Cubit<ReviewPromptState> {
  ReviewPromptCubit({
    required this.store,
    required this.repository,
    this.policy = const ReviewPromptPolicy(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(store.state());

  final ReviewLocalStore store;
  final ReviewRepository repository;
  final ReviewPromptPolicy policy;
  final DateTime Function() _now;
  bool _requesting = false;

  /// Records an engagement completion and requests the native review sheet
  /// when the policy allows it.
  Future<void> onPositiveMoment() async {
    if (_requesting) return;
    _requesting = true;
    try {
      final now = _now();
      final old = store.state();
      final updated = ReviewPromptState(
        completedMoments: old.completedMoments + 1,
        requestCount: old.requestCount,
        lastRequestedAt: old.lastRequestedAt,
      );
      await store.save(updated);
      emit(updated);
      if (!policy.shouldPrompt(updated, now)) return;
      // Persisted before the sheet is requested, mirroring SharePromptCubit:
      // even a failed sheet request keeps its cooldown.
      final requested = ReviewPromptState(
        completedMoments: updated.completedMoments,
        requestCount: updated.requestCount + 1,
        lastRequestedAt: now,
      );
      await store.save(requested);
      emit(requested);
      await repository.requestNativeReview();
    } catch (_) {
      // A review prompt must never interrupt the completion flow.
    } finally {
      _requesting = false;
    }
  }

  /// Settings entry point: opens the store listing directly (no quota).
  Future<void> rateFromSettings() async {
    try {
      await repository.openStorePage();
    } catch (_) {
      // A failed store launch stays silent; the tile remains tappable.
    }
  }
}
