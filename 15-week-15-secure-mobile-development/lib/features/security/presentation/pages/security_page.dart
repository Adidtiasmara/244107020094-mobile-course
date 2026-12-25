import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routes.dart';
import '../providers/security_providers.dart';

/// Status keamanan perangkat dan uji kontrol keamanan yang dipakai aplikasi.
class SecurityPage extends ConsumerWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasApiKey = ref.watch(hasApiKeyProvider);
    final checks = ref.watch(securityCheckProvider);
    final results = checks.value ?? const <SecurityCheckResult>[];
    final passed = results.where((result) => result.passed).length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: const Text('Keamanan'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.key_outlined),
            title: const Text('API key Gemini'),
            subtitle: Text(
              hasApiKey.when(
                data: (value) => value
                    ? 'Tersimpan di secure storage. Hapus lewat Asisten AI.'
                    : 'Tidak ada key tersimpan',
                loading: () => 'Memeriksa...',
                error: (_, _) => 'Secure storage tidak dapat dibaca',
              ),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.build_outlined),
            title: Text('Jenis build'),
            subtitle: Text(
              kReleaseMode
                  ? 'Release, log aplikasi dimatikan'
                  : 'Bukan release, log yang disamarkan dapat aktif',
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: checks.isLoading
                  ? null
                  : () => ref.read(securityCheckProvider.notifier).run(),
              icon: const Icon(Icons.verified_user_outlined),
              label: const Text('Jalankan uji keamanan'),
            ),
          ),
          if (results.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '$passed dari ${results.length} uji lulus',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final result in results)
              ListTile(
                leading: Icon(
                  result.passed ? Icons.check_circle : Icons.cancel,
                  color: result.passed
                      ? Colors.green
                      : Theme.of(context).colorScheme.error,
                  semanticLabel: result.passed ? 'Lulus' : 'Gagal',
                ),
                title: Text(result.title),
                subtitle: Text('${result.detail}\n${result.finding}'),
                isThreeLine: true,
              ),
          ],
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Uji memakai nilai palsu dan entri penyimpanan sementara. '
              'API key dan catatan tidak dibaca atau diubah.',
            ),
          ),
        ],
      ),
    );
  }
}
