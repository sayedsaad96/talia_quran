import '../entities/review_prompt_state.dart';

/// Google Play and the App Store enforce strict per-user quotas on the
/// native review sheet, so this gate asks sparingly and only after real
/// engagement.
final class ReviewPromptPolicy {
  const ReviewPromptPolicy();

  /// The first ask waits for enough completed moments to signal an engaged
  /// user; between asks the gate cools down for one quarter.
  static const int minCompletedMoments = 3;
  static const int maxRequests = 3;
  static const Duration cooldown = Duration(days: 90);

  bool shouldPrompt(ReviewPromptState state, DateTime now) {
    if (state.requestCount >= maxRequests) return false;
    if (state.completedMoments < minCompletedMoments) return false;
    final last = state.lastRequestedAt;
    if (last == null) return true;
    return now.difference(last) >= cooldown;
  }
}
