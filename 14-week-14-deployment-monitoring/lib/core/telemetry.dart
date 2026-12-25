import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kontrak monitoring. Hanya data non-sensitif yang boleh lewat sini: nama
/// layar dan aksi, bukan isi catatan, email, token, atau pengenal pengguna.
abstract class Telemetry {
  /// Apakah sinyal benar-benar dikirim ke layanan monitoring.
  bool get isActive;

  /// Event `beta_feedback_sent`: tester menandai sudah memberi umpan balik.
  /// [screenName] adalah nama layar tempat aksi dilakukan.
  Future<void> logBetaFeedbackSent({required String screenName});

  /// Mengirim satu error non-fatal buatan untuk memverifikasi Crashlytics.
  Future<void> recordTestError();
}

/// Dipakai saat Firebase tidak tersedia, misalnya pada test.
class NoopTelemetry implements Telemetry {
  const NoopTelemetry();

  @override
  bool get isActive => false;

  @override
  Future<void> logBetaFeedbackSent({required String screenName}) async {}

  @override
  Future<void> recordTestError() async {}
}

/// Diganti dengan implementasi Firebase di `main()`.
final telemetryProvider = Provider<Telemetry>((ref) => const NoopTelemetry());

/// Menampilkan tombol error uji. Aktifkan hanya pada build uji:
/// `flutter run --release --dart-define=BETA_TOOLS=true`.
final betaToolsProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('BETA_TOOLS'),
);
