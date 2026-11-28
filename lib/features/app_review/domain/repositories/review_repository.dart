/// Store-facing review actions, isolated so callers and tests never touch
/// the platform plugin directly.
abstract class ReviewRepository {
  /// Shows the native in-app review sheet (Google Play / StoreKit). The
  /// store APIs may silently decline the request when their quota is
  /// exhausted; this call returns normally either way.
  Future<void> requestNativeReview();

  /// Opens the store listing page directly. Not quota-limited.
  Future<void> openStorePage();
}
