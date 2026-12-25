import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week7_clean_notes/features/ai_chat/domain/repositories/api_key_store.dart';
import 'package:week7_clean_notes/features/security/presentation/pages/security_page.dart';
import 'package:week7_clean_notes/features/security/presentation/providers/security_providers.dart';
import 'package:week7_clean_notes/routes.dart';

const userKey = 'KEY_PENGGUNA_PALSU';

/// Penyimpanan rusak: `clear` tidak menghapus apa pun.
class StuckStore implements ApiKeyStore {
  String? value;

  @override
  Future<void> save(String key) async => value = key;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> clear() async {}
}

class BrokenStore extends StuckStore {
  @override
  Future<void> save(String key) => throw StateError('rahasia internal');
}

void main() {
  Future<void> runChecks(WidgetTester tester, {ApiKeyStore? store}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (store != null) securityTestStoreProvider.overrideWithValue(store),
        ],
        child: const MaterialApp(home: SecurityPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jalankan uji keamanan'));
    await tester.pumpAndSettle();
  }

  testWidgets('semua uji lulus tanpa menyentuh atau menampilkan API key', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'ai_api_key': userKey});
    await runChecks(tester);

    expect(find.text('3 dari 3 uji lulus'), findsOneWidget);
    expect(find.textContaining('Tersimpan di secure storage'), findsOneWidget);
    expect(find.textContaining(userKey), findsNothing);
    expect(find.textContaining(securityTestValue), findsNothing);
    expect(await const FlutterSecureStorage().readAll(), {
      'ai_api_key': userKey,
    });
  });

  testWidgets('status menjelaskan jika tidak ada key', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await runChecks(tester);
    expect(find.text('Tidak ada key tersimpan'), findsOneWidget);
  });

  testWidgets('uji gagal jika data tidak benar-benar terhapus', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await runChecks(tester, store: StuckStore());
    expect(find.text('2 dari 3 uji lulus'), findsOneWidget);
    expect(find.textContaining('masih ada'), findsOneWidget);
  });

  testWidgets('error penyimpanan tidak menampilkan detail internal', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await runChecks(tester, store: BrokenStore());
    expect(find.text('2 dari 3 uji lulus'), findsOneWidget);
    expect(find.textContaining('rahasia internal'), findsNothing);
  });

  testWidgets('halaman dibuka dari Pengaturan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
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
    await tester.tap(find.byKey(const Key('security-tile')));
    await tester.pumpAndSettle();
    expect(find.byType(SecurityPage), findsOneWidget);
  });
}
