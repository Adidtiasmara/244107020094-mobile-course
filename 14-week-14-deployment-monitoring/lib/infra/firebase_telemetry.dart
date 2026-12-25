import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../core/telemetry.dart';
import '../firebase_options.dart';

class FirebaseTelemetry implements Telemetry {
  const FirebaseTelemetry();

  @override
  bool get isActive => true;

  @override
  Future<void> logBetaFeedbackSent({required String screenName}) {
    return FirebaseAnalytics.instance.logEvent(
      name: 'beta_feedback_sent',
      parameters: {'screen_name': screenName},
    );
  }

  @override
  Future<void> recordTestError() {
    return FirebaseCrashlytics.instance.recordError(
      StateError('Error uji non-fatal Week 14'),
      StackTrace.current,
      reason: 'verifikasi Crashlytics',
    );
  }
}

/// Menyalakan Firebase dan penangkap error global.
///
/// Kegagalan Firebase tidak boleh menghalangi aplikasi terbuka, sehingga
/// monitoring dimatikan dan aplikasi tetap berjalan.
Future<Telemetry> initTelemetry() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    debugPrint('Firebase gagal dimulai, monitoring nonaktif: $error');
    return const NoopTelemetry();
  }

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  return const FirebaseTelemetry();
}
