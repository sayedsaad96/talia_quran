import 'dart:io';

import 'package:in_app_review/in_app_review.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/repositories/review_repository.dart';

/// Wraps the in_app_review plugin behind [ReviewRepository].
final class InAppReviewRepositoryImpl implements ReviewRepository {
  InAppReviewRepositoryImpl({InAppReview? review})
    : _review = review ?? InAppReview.instance;
  final InAppReview _review;

  @override
  Future<void> requestNativeReview() async {
    // Availability and quota decisions belong to the store APIs; both decline
    // silently, so a false result or exhausted quota is a no-op here.
    if (!await _review.isAvailable()) return;
    await _review.requestReview();
  }

  @override
  Future<void> openStorePage() async {
    if (Platform.isIOS) {
      const id = AppConstants.iosAppStoreId;
      if (id.isEmpty) return; // Fill AppConstants.iosAppStoreId to enable iOS.
      await _review.openStoreListing(appStoreId: id);
      return;
    }
    await _review.openStoreListing();
  }
}
