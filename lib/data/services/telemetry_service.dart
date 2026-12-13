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

  /// Test builds only: `--dart-define=CRASH_TEST=dart` records a non-fatal
  /// and throws an uncaught Dart error; `CRASH_TEST=native` crashes the app
  /// natively. Reports are sent on the next launch.
  static const String _crashTest = String.fromEnvironment('CRASH_TEST');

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

    if (_crashTest == 'native') {
      Timer(const Duration(seconds: 3), FirebaseCrashlytics.instance.crash);
    } else if (_crashTest.isNotEmpty) {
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
