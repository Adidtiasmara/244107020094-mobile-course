import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/telemetry.dart';
import '../../../../routes.dart';
import '../providers/monitoring_providers.dart';

/// Halaman uji telemetry: status Firebase, tombol uji, dan log hasilnya.
class MonitoringPage extends ConsumerWidget {
  const MonitoringPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(telemetryProvider).isActive;
    final log = ref.watch(monitoringLogProvider);
    final notifier = ref.read(monitoringLogProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: const Text('Monitoring'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(
              active ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              color: active ? colors.primary : colors.error,
            ),
            title: Text(active ? 'Firebase aktif' : 'Firebase tidak aktif'),
            subtitle: const Text('Crashlytics dan Analytics'),
          ),
          const Divider(height: 1),
          ListTile(
            key: const Key('beta-feedback-tile'),
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('Tandai umpan balik beta terkirim'),
            subtitle: const Text(
              'Hanya mencatat nama layar, tanpa isi catatan atau identitas',
            ),
            onTap: notifier.sendFeedbackEvent,
          ),
          if (ref.watch(betaToolsProvider))
            ListTile(
              key: const Key('test-error-tile'),
              leading: const Icon(Icons.bug_report_outlined),
              title: const Text('Kirim error uji (non-fatal)'),
              subtitle: const Text('Khusus build uji Crashlytics'),
              onTap: notifier.sendTestError,
            ),
          const Divider(height: 1),
          ListTile(
            title: Text(
              'Log uji (${log.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: const Text('Dikosongkan saat aplikasi ditutup'),
            trailing: TextButton(
              onPressed: log.isEmpty ? null : notifier.clear,
              child: const Text('Hapus'),
            ),
          ),
          if (log.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Belum ada log. Tekan salah satu tombol uji di atas.',
              ),
            ),
          for (final entry in log)
            ListTile(
              leading: Icon(
                entry.success
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: entry.success ? colors.primary : colors.error,
              ),
              title: Text(entry.signal),
              subtitle: Text('${_clock(entry.time)}\n${entry.message}'),
              isThreeLine: true,
            ),
        ],
      ),
    );
  }
}

String _clock(DateTime time) => [
  time.hour,
  time.minute,
  time.second,
].map((part) => part.toString().padLeft(2, '0')).join(':');
