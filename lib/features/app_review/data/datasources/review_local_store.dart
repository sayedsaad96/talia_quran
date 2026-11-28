import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/review_prompt_state.dart';

/// Review-prompt bookkeeping stays on this device and never leaves it.
final class ReviewLocalStore {
  ReviewLocalStore(this._prefs);
  final SharedPreferences _prefs;

  static const _stateKey = 'app_review_prompt_state_v1';

  ReviewPromptState state() {
    final raw = _prefs.getString(_stateKey);
    if (raw == null) return const ReviewPromptState();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return ReviewPromptState(
        completedMoments: j['completedMoments'] as int,
        requestCount: j['requestCount'] as int,
        lastRequestedAt: j['lastRequestedAt'] == null
            ? null
            : DateTime.parse(j['lastRequestedAt'] as String),
      );
    } catch (_) {
      return const ReviewPromptState();
    }
  }

  Future<void> save(ReviewPromptState value) async {
    await _prefs.setString(
      _stateKey,
      jsonEncode({
        'completedMoments': value.completedMoments,
        'requestCount': value.requestCount,
        'lastRequestedAt': value.lastRequestedAt?.toIso8601String(),
      }),
    );
  }
}
