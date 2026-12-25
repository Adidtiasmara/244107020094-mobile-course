import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/telemetry.dart';

/// Satu baris log uji. Hanya memuat nama sinyal dan hasilnya, tanpa data
/// pengguna.
class MonitoringLogEntry {
  const MonitoringLogEntry({
    required this.time,
    required this.signal,
    required this.message,
    required this.success,
  });

  final DateTime time;
  final String signal;
  final String message;
  final bool success;
}

/// Log uji selama aplikasi terbuka, terbaru di atas.
///
/// "Berhasil" berarti sinyal sudah diserahkan ke Firebase di perangkat.
/// Penerimaan di server tetap harus diperiksa di dashboard.
class MonitoringLogNotifier extends Notifier<List<MonitoringLogEntry>> {
  @override
  List<MonitoringLogEntry> build() => const [];

  Future<void> sendFeedbackEvent() => _run(
    signal: 'beta_feedback_sent',
    message: 'Event diserahkan ke Analytics (screen_name: monitoring)',
    action: (telemetry) =>
        telemetry.logBetaFeedbackSent(screenName: 'monitoring'),
  );

  Future<void> sendTestError() => _run(
    signal: 'Error uji non-fatal',
    message:
        'Dicatat Crashlytics. Tutup lalu buka lagi aplikasi agar laporan '
        'terkirim',
    action: (telemetry) => telemetry.recordTestError(),
  );

  void clear() => state = const [];

  Future<void> _run({
    required String signal,
    required String message,
    required Future<void> Function(Telemetry telemetry) action,
  }) async {
    final telemetry = ref.read(telemetryProvider);
    var success = telemetry.isActive;
    var result = success ? message : 'Tidak dikirim, Firebase tidak aktif';
    if (success) {
      try {
        await action(telemetry);
      } catch (error) {
        success = false;
        result = 'Gagal: ${error.runtimeType}';
      }
    }
    state = [
      MonitoringLogEntry(
        time: DateTime.now(),
        signal: signal,
        message: result,
        success: success,
      ),
      ...state,
    ];
  }
}

final monitoringLogProvider =
    NotifierProvider<MonitoringLogNotifier, List<MonitoringLogEntry>>(
      MonitoringLogNotifier.new,
    );
