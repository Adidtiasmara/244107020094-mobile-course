import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week7_clean_notes/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna dapat menambah lalu mencari catatan', (tester) async {
    // main() mengalihkan FlutterError.onError ke Crashlytics; kembalikan agar
    // kegagalan tetap terbaca oleh test.
    final originalOnError = FlutterError.onError;
    await app.main();
    FlutterError.onError = originalOnError;
    await tester.pump(const Duration(seconds: 3));
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot('qa-initial');

    final title = 'QA Week 12 ${DateTime.now().millisecondsSinceEpoch}';
    await tester.tap(find.byKey(const Key('add-note-button')));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pump(const Duration(milliseconds: 300));
    await binding.takeScreenshot('qa-invalid-title');
    expect(find.text('Judul tidak boleh kosong'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('note-title-field')), title);
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pump(const Duration(seconds: 2));
    await binding.takeScreenshot('qa-add-note');
    expect(find.text(title), findsOneWidget);

    await tester.enterText(find.byKey(const Key('note-search-field')), title);
    await tester.pump(const Duration(milliseconds: 500));
    await binding.takeScreenshot('qa-search-note');
    expect(find.text(title), findsNWidgets(2));
  });
}
