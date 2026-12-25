import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../infra/network.dart';
import '../../../../infra/safe_log.dart';
import '../../../ai_chat/data/repositories/secure_api_key_store.dart';
import '../../../ai_chat/domain/repositories/api_key_store.dart';
import '../../../ai_chat/presentation/providers/ai_chat_providers.dart';

/// Nilai palsu untuk uji. Bukan kredensial.
const securityTestValue = 'NILAI_UJI_PALSU';

class SecurityCheckResult {
  const SecurityCheckResult({
    required this.title,
    required this.finding,
    required this.detail,
    required this.passed,
  });

  final String title;

  /// Temuan terkait di `docs/security-review.md`.
  final String finding;
  final String detail;
  final bool passed;
}

/// Entri terpisah dari API key pengguna, sehingga uji tidak pernah membaca,
/// menimpa, atau menghapus key yang sedang dipakai.
final securityTestStoreProvider = Provider<ApiKeyStore>(
  (ref) => const SecureApiKeyStore(keyName: 'security_self_test'),
);

/// Hanya status ada atau tidak. Nilai key tidak pernah sampai ke UI.
final hasApiKeyProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(aiChatRepositoryProvider).hasApiKey(),
  retry: (retryCount, error) => null,
);

/// Menjalankan kontrol keamanan yang sama dengan yang dipakai aplikasi.
class SecurityCheckNotifier extends AsyncNotifier<List<SecurityCheckResult>> {
  @override
  Future<List<SecurityCheckResult>> build() async => const [];

  Future<void> run() async {
    state = const AsyncLoading();
    final results = [_checkHttps(), _checkLog(), await _checkStorage()];
    if (ref.mounted) state = AsyncData(results);
  }

  SecurityCheckResult _checkHttps() {
    const insecureUrl = 'http://api.example.com';
    var rejected = false;
    try {
      requireSecureBaseUrl(insecureUrl);
    } on ArgumentError {
      rejected = true;
    }
    return SecurityCheckResult(
      title: 'Alamat HTTP ditolak',
      finding: 'SEC-003 / M5',
      detail: '$insecureUrl ${rejected ? 'ditolak' : 'diterima'}',
      passed: rejected,
    );
  }

  SecurityCheckResult _checkLog() {
    final line = describeRequest(
      RequestOptions(
        method: 'GET',
        baseUrl: 'https://api.example.com',
        path: '/notes',
        queryParameters: {'token': securityTestValue},
        headers: {'Authorization': securityTestValue},
      ),
    );
    return SecurityCheckResult(
      title: 'Log tidak memuat token',
      finding: 'M6',
      detail: 'Tercatat: $line',
      passed: !line.contains(securityTestValue),
    );
  }

  Future<SecurityCheckResult> _checkStorage() async {
    final store = ref.read(securityTestStoreProvider);
    var passed = false;
    String detail;
    try {
      await store.save(securityTestValue);
      final saved = await store.read() == securityTestValue;
      await store.clear();
      final cleared = await store.read() == null;
      passed = saved && cleared;
      detail =
          'Simpan dan baca: ${saved ? 'berhasil' : 'gagal'}. '
          'Setelah dihapus: ${cleared ? 'kosong' : 'masih ada'}.';
    } catch (error) {
      logFailure('Uji secure storage', error);
      detail = 'Secure storage tidak dapat dipakai.';
    }
    return SecurityCheckResult(
      title: 'Secure storage dapat dihapus',
      finding: 'SEC-008 / M1, M9',
      detail: detail,
      passed: passed,
    );
  }
}

final securityCheckProvider =
    AsyncNotifierProvider.autoDispose<
      SecurityCheckNotifier,
      List<SecurityCheckResult>
    >(SecurityCheckNotifier.new);
