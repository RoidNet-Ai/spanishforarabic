import 'dart:async';

import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config/app_config.dart';

/// Store rating, exactly as the owner rules ask: only after a real value
/// moment, at most once every 90 days and at most 3 times ever, never at
/// launch, and it never blocks the app.
class ReviewPrompt {
  ReviewPrompt._();

  static const _countKey = 'review_count';
  static const _lastKey = 'review_last_ms';

  static Future<void> maybeAsk(SharedPreferences prefs) async {
    final count = prefs.getInt(_countKey) ?? 0;
    if (count >= 3) return;
    final last = prefs.getInt(_lastKey) ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (last != 0 && now - last < const Duration(days: 90).inMilliseconds) {
      return;
    }
    // Persist before asking, so a crash cannot make it ask twice.
    await prefs.setInt(_countKey, count + 1);
    await prefs.setInt(_lastKey, now);
    try {
      final review = InAppReview.instance;
      final available = await review.isAvailable().timeout(
        const Duration(seconds: 3),
        onTimeout: () => false,
      );
      if (available) {
        await review.requestReview().timeout(
          const Duration(seconds: 3),
          onTimeout: () {},
        );
      }
    } catch (_) {
      // Silent: a rating prompt is never worth an error on screen.
    }
  }

  /// The settings button: every press must respond, so it falls back to the
  /// app's store page when the in-app sheet does not open.
  static Future<void> openFromSettings() async {
    try {
      final review = InAppReview.instance;
      final available = await review.isAvailable().timeout(
        const Duration(seconds: 3),
        onTimeout: () => false,
      );
      if (available) {
        await review.requestReview().timeout(
          const Duration(seconds: 3),
          onTimeout: () {},
        );
        return;
      }
    } catch (_) {
      // Fall through to the store page.
    }
    await openStore();
  }

  static Future<void> openStore() async {
    final uri = Uri.parse(AppConfig.playStoreUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
