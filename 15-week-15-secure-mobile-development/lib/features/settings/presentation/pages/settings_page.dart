import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format.dart';
import '../../../../routes.dart';
import '../providers/settings_providers.dart';

/// Halaman preferensi: tema gelap dan waktu terakhir dibuka.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(darkModeProvider);
    final lastOpened = ref.watch(lastOpenedProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Tema gelap'),
            subtitle: const Text('Disimpan dengan SharedPreferences'),
            value: darkMode.value ?? false,
            onChanged: darkMode.isLoading
                ? null
                : (_) => ref.read(darkModeProvider.notifier).toggle(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Terakhir dibuka'),
            subtitle: Text(
              lastOpened.when(
                data: (value) {
                  final parsed = DateTime.tryParse(value ?? '');
                  return parsed == null ? '-' : formatDateTime(parsed);
                },
                loading: () => 'Memuat...',
                error: (error, _) => 'Gagal membaca preferensi',
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            key: const Key('monitoring-tile'),
            leading: const Icon(Icons.monitor_heart_outlined),
            title: const Text('Monitoring'),
            subtitle: const Text('Uji Crashlytics dan Analytics, lihat log'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.monitoring),
          ),
          const Divider(height: 1),
          ListTile(
            key: const Key('security-tile'),
            leading: const Icon(Icons.shield_outlined),
            title: const Text('Keamanan'),
            subtitle: const Text('Status API key dan uji keamanan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.security),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Preferensi kecil (tema, waktu terakhir dibuka) disimpan sebagai '
              'key-value. Daftar catatan tidak pernah disimpan di sini karena '
              'koleksi butuh query dan update parsial.',
            ),
          ),
        ],
      ),
    );
  }
}
