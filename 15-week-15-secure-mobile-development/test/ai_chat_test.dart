import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_clean_notes/core/failures.dart';
import 'package:week7_clean_notes/features/ai_chat/domain/entities/chat_message.dart';
import 'package:week7_clean_notes/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:week7_clean_notes/features/ai_chat/domain/usecases/send_chat_message.dart';
import 'package:week7_clean_notes/features/ai_chat/presentation/pages/ai_chat_page.dart';
import 'package:week7_clean_notes/features/ai_chat/presentation/providers/ai_chat_providers.dart';

class FakeAiChatRepository implements AiChatRepository {
  FakeAiChatRepository({
    this.fail = false,
    this.failMessage = 'AI sedang offline',
  });

  final bool fail;
  final String failMessage;
  final List<List<ChatMessage>> histories = [];
  String? savedKey;

  @override
  Stream<String> streamAnswer({required List<ChatMessage> history}) async* {
    histories.add(history);
    if (fail) throw NetworkFailure(failMessage);
    yield 'Halo';
    yield ' dari AI';
  }

  @override
  Future<void> saveApiKey(String key) async {
    savedKey = key;
  }

  @override
  Future<bool> hasApiKey() async => savedKey != null;

  @override
  Future<void> deleteApiKey() async => savedKey = null;
}

void main() {
  test('SendChatMessage meneruskan streaming jawaban dan history', () async {
    final repository = FakeAiChatRepository();
    final useCase = SendChatMessage(repository);

    await expectLater(
      useCase.call(history: [const ChatMessage.user('Halo')]),
      emitsInOrder(['Halo', ' dari AI']),
    );
    expect(repository.histories.single.single.text, 'Halo');
  });

  test('chat membatasi history untuk menjaga payload tetap kecil', () async {
    final repository = FakeAiChatRepository();
    final container = ProviderContainer(
      overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    for (var index = 0; index < 8; index++) {
      await container.read(aiChatProvider.notifier).send('Pertanyaan $index');
    }

    final state = container.read(aiChatProvider);
    expect(state.messages, hasLength(ChatNotifier.maxHistoryMessages));
    expect(repository.histories.last.length, lessThanOrEqualTo(12));
  });

  test('SendChatMessage menolak pertanyaan kosong', () async {
    final useCase = SendChatMessage(FakeAiChatRepository());

    await expectLater(
      useCase.call(history: [const ChatMessage.user('   ')]),
      emitsError(isA<ValidationFailure>()),
    );
  });

  testWidgets('chat menampilkan jawaban streaming dari repository', (
    tester,
  ) async {
    final repository = FakeAiChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: AiChatPage()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Halo');
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();

    expect(find.text('Halo dari AI'), findsOneWidget);
  });

  testWidgets('dialog API key menyimpan input tanpa error lifecycle', (
    tester,
  ) async {
    final repository = FakeAiChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: AiChatPage()),
      ),
    );

    await tester.tap(find.byTooltip('Atur API key'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'KEY_PLACEHOLDER');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(repository.savedKey, 'KEY_PLACEHOLDER');
  });

  testWidgets('key tersimpan dapat dihapus dan tidak pernah ditampilkan', (
    tester,
  ) async {
    final repository = FakeAiChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: AiChatPage()),
      ),
    );

    await tester.tap(find.byTooltip('Atur API key'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus key'), findsNothing);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    repository.savedKey = 'KEY_PLACEHOLDER';
    await tester.tap(find.byTooltip('Atur API key'));
    await tester.pumpAndSettle();
    expect(find.text('KEY_PLACEHOLDER'), findsNothing);
    await tester.tap(find.text('Hapus key'));
    await tester.pumpAndSettle();

    expect(repository.savedKey, isNull);
    expect(find.text('API key dihapus dari perangkat.'), findsOneWidget);
  });

  for (final message in ['AI sedang offline', 'AI sedang offline.']) {
    testWidgets('banner fallback memakai satu titik untuk "$message"', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            aiChatRepositoryProvider.overrideWithValue(
              FakeAiChatRepository(fail: true, failMessage: message),
            ),
          ],
          child: const MaterialApp(home: AiChatPage()),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Halo');
      await tester.tap(find.byTooltip('Kirim'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'AI tidak tersedia: AI sedang offline. Jawaban fallback ditampilkan.',
        ),
        findsOneWidget,
      );
    });
  }

  test('chat memakai fallback ketika layanan AI gagal', () async {
    final container = ProviderContainer(
      overrides: [
        aiChatRepositoryProvider.overrideWithValue(
          FakeAiChatRepository(fail: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(aiChatProvider.notifier).send('Halo');
    final state = container.read(aiChatProvider);

    expect(state.usedFallback, isTrue);
    expect(state.messages.last.text, startsWith('Halo! Saya tetap'));
    expect(state.error, 'AI sedang offline');
  });
}
