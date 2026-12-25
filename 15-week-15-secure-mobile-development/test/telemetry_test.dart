import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week7_clean_notes/core/telemetry.dart';
import 'package:week7_clean_notes/features/monitoring/presentation/pages/monitoring_page.dart';
import 'package:week7_clean_notes/routes.dart';

class FakeTelemetry implements Telemetry {
  FakeTelemetry({this.fail = false});

  final bool fail;
  final List<String> feedbackScreens = [];
  int testErrors = 0;

  @override
  bool get isActive => true;

  @override
  Future<void> logBetaFeedbackSent({required String screenName}) async {
    if (fail) throw StateError('simulasi');
    feedbackScreens.add(screenName);
  }

  @override
  Future<void> recordTestError() async => testErrors++;
}

void main() {
  Future<void> pumpMonitoring(
    WidgetTester tester,
    Telemetry telemetry, {
    bool betaTools = false,
  }) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          telemetryProvider.overrideWithValue(telemetry),
          betaToolsProvider.overrideWithValue(betaTools),
        ],
        child: const MaterialApp(home: MonitoringPage()),
      ),
    );
  }

  final feedback = find.byKey(const Key('beta-feedback-tile'));
  final testError = find.byKey(const Key('test-error-tile'));

  testWidgets('umpan balik beta hanya mencatat nama layar dan masuk log', (
    tester,
  ) async {
    final telemetry = FakeTelemetry();
    await pumpMonitoring(tester, telemetry);
    expect(find.text('Log uji (0)'), findsOneWidget);
    expect(testError, findsNothing);

    await tester.tap(feedback);
    await tester.pumpAndSettle();

    expect(telemetry.feedbackScreens, ['monitoring']);
    expect(find.text('Log uji (1)'), findsOneWidget);
    expect(find.text('beta_feedback_sent'), findsOneWidget);
  });

  testWidgets('error uji pada build uji masuk log dan log bisa dihapus', (
    tester,
  ) async {
    final telemetry = FakeTelemetry();
    await pumpMonitoring(tester, telemetry, betaTools: true);

    await tester.tap(testError);
    await tester.pumpAndSettle();
    expect(telemetry.testErrors, 1);
    expect(find.text('Error uji non-fatal'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Log uji (0)'), findsOneWidget);
  });

  testWidgets('kegagalan pengiriman tampil di log', (tester) async {
    await pumpMonitoring(tester, FakeTelemetry(fail: true));
    await tester.tap(feedback);
    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal: StateError'), findsOneWidget);
  });

  testWidgets('log tidak mengaku terkirim saat Firebase tidak aktif', (
    tester,
  ) async {
    await pumpMonitoring(tester, const NoopTelemetry());
    await tester.tap(feedback);
    await tester.pumpAndSettle();
    expect(find.text('Firebase tidak aktif'), findsOneWidget);
    expect(find.textContaining('Tidak dikirim'), findsOneWidget);
  });

  testWidgets('halaman Monitoring dibuka dari Pengaturan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final GoRouter router = container.read(routerProvider);
    router.go(AppRoutes.settings);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('monitoring-tile')));
    await tester.pumpAndSettle();
    expect(find.byType(MonitoringPage), findsOneWidget);
  });
}
