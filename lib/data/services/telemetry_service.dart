import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crash reporting (Crashlytics) and usage logs (Analytics).
///
/// Collection is off in debug builds. If the app was built without
/// `android/app/google-services.json`, Firebase is unavailable and this is a
/// no-op, so local and contributor builds keep working.
class TelemetryService {
  TelemetryService._();

  /// Build with `--dart-define=CRASH_TEST=true` to send a test error on launch.
  static const bool _crashTest = bool.fromEnvironment('CRASH_TEST');

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Telemetry disabled (Firebase not configured): $e');
      return;
    }

    final collect = !kDebugMode;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(collect);
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(collect);
    if (!collect) return;

    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    if (_crashTest) {
      await FirebaseCrashlytics.instance.recordError(
        Exception('Crashlytics test (non-fatal)'),
        StackTrace.current,
        reason: 'CRASH_TEST build',
      );
      Timer(const Duration(seconds: 3), () {
        throw StateError('Crashlytics test (fatal Dart error)');
      });
    }
  }
}
