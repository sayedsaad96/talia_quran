/// Device-local bookkeeping for the quota-protected store review prompt.
final class ReviewPromptState {
  const ReviewPromptState({
    this.completedMoments = 0,
    this.requestCount = 0,
    this.lastRequestedAt,
  });

  /// Positive completions recorded so far (finished sessions, wirds, ...).
  final int completedMoments;

  /// Native review sheets requested during this install's lifetime.
  final int requestCount;
  final DateTime? lastRequestedAt;
}
