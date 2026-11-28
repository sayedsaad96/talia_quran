import 'package:flutter_test/flutter_test.dart';
import 'package:talia_quran/features/app_review/domain/entities/review_prompt_state.dart';
import 'package:talia_quran/features/app_review/domain/services/review_prompt_policy.dart';

void main() {
  const policy = ReviewPromptPolicy();
  final now = DateTime.utc(2026, 11, 28);

  test('only an engaged user with no ask history is prompted', () {
    expect(policy.shouldPrompt(const ReviewPromptState(), now), isFalse);
    expect(
      policy.shouldPrompt(const ReviewPromptState(completedMoments: 2), now),
      isFalse,
    );
    expect(
      policy.shouldPrompt(const ReviewPromptState(completedMoments: 3), now),
      isTrue,
    );
  });

  test('the 90 day cooldown boundary is inclusive', () {
    final state = ReviewPromptState(
      completedMoments: 3,
      requestCount: 1,
      lastRequestedAt: now,
    );
    expect(policy.shouldPrompt(state, now), isFalse);
    expect(
      policy.shouldPrompt(
        state,
        now.add(
          ReviewPromptPolicy.cooldown - const Duration(milliseconds: 1),
        ),
      ),
      isFalse,
    );
    expect(policy.shouldPrompt(state, now.add(ReviewPromptPolicy.cooldown)), isTrue);
  });

  test('the lifetime cap stops prompts even past the cooldown', () {
    const state = ReviewPromptState(
      completedMoments: 3,
      requestCount: ReviewPromptPolicy.maxRequests,
    );
    expect(policy.shouldPrompt(state, now.add(ReviewPromptPolicy.cooldown)), isFalse);
  });
}
