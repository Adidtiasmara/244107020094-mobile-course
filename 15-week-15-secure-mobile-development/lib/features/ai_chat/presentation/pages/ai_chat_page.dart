import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/failures.dart';
import '../../../../routes.dart';
import '../../domain/entities/chat_message.dart';
import '../providers/ai_chat_providers.dart';

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  Future<void> _manageApiKey() async {
    final repository = ref.read(aiChatRepositoryProvider);
    try {
      final hasKey = await repository.hasApiKey();
      if (!mounted) return;
      final result = await showDialog<_ApiKeyResult>(
        context: context,
        builder: (context) => _ApiKeyDialog(canDelete: hasKey),
      );
      if (result == null) return;
      if (!result.delete && result.key.trim().isEmpty) return;
      if (result.delete) {
        await repository.deleteApiKey();
      } else {
        await repository.saveApiKey(result.key);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.delete
                ? 'API key dihapus dari perangkat.'
                : 'API key disimpan secara aman.',
          ),
        ),
      );
    } on Failure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penyimpanan API key gagal.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // The app bar only listens to the boolean it needs, not the whole chat state.
    final hasMessages = ref.watch(
      aiChatProvider.select((state) => state.messages.isNotEmpty),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: const Text('Asisten Catatan'),
        actions: [
          IconButton(
            tooltip: 'Atur API key',
            icon: const Icon(Icons.key_outlined),
            onPressed: _manageApiKey,
          ),
          IconButton(
            tooltip: 'Percakapan baru',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: hasMessages
                ? () => ref.read(aiChatProvider.notifier).clearConversation()
                : null,
          ),
        ],
      ),
      body: const Column(
        children: [
          _ChatNotice(),
          Expanded(child: _ChatMessages()),
          _ChatComposer(),
        ],
      ),
    );
  }
}

/// Rebuilds only when the error banner values change.
class _ChatNotice extends ConsumerWidget {
  const _ChatNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(aiChatProvider.select((state) => state.error));
    final usedFallback = ref.watch(
      aiChatProvider.select((state) => state.usedFallback),
    );
    if (error == null) return const SizedBox.shrink();
    // Sebagian pesan error sudah diakhiri titik.
    final reason = error.endsWith('.')
        ? error.substring(0, error.length - 1)
        : error;

    return MaterialBanner(
      content: Text(
        usedFallback
            ? 'AI tidak tersedia: $reason. Jawaban fallback ditampilkan.'
            : error,
      ),
      leading: Icon(usedFallback ? Icons.offline_bolt : Icons.warning_amber),
      actions: [
        TextButton(
          onPressed: () =>
              ref.read(aiChatProvider.notifier).clearConversation(),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

/// Keeps the streamed list and its repaint work isolated from the composer.
class _ChatMessages extends ConsumerStatefulWidget {
  const _ChatMessages();

  @override
  ConsumerState<_ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends ConsumerState<_ChatMessages> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(
      aiChatProvider.select((state) => state.messages),
    );
    ref.listen(aiChatProvider.select((state) => state.messages.length), (
      previous,
      next,
    ) {
      if (previous != next) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    });

    if (messages.isEmpty) return const _EmptyChatState();

    return RepaintBoundary(
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: messages.length,
        itemBuilder: (context, index) =>
            _MessageBubble(message: messages[index]),
      ),
    );
  }
}

/// Rebuilds only when the sending flag changes.
class _ChatComposer extends ConsumerStatefulWidget {
  const _ChatComposer();

  @override
  ConsumerState<_ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends ConsumerState<_ChatComposer> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _inputController.text;
    _inputController.clear();
    await ref.read(aiChatProvider.notifier).send(text);
  }

  @override
  Widget build(BuildContext context) {
    final isSending = ref.watch(
      aiChatProvider.select((state) => state.isSending),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(
                  hintText: 'Tanyakan sesuatu tentang catatan...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Kirim',
              onPressed: isSending ? null : _send,
              icon: isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _ApiKeyResult = ({bool delete, String key});

class _ApiKeyDialog extends StatefulWidget {
  const _ApiKeyDialog({required this.canDelete});

  final bool canDelete;

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Atur API key'),
      content: TextField(
        controller: _controller,
        obscureText: true,
        autofocus: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: const InputDecoration(
          labelText: 'Gemini API key',
          hintText: 'Masukkan key tanpa membagikannya',
        ),
      ),
      actions: [
        if (widget.canDelete)
          TextButton(
            onPressed: () => Navigator.of(context).pop((delete: true, key: '')),
            child: const Text('Hapus key'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop((delete: false, key: _controller.text)),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Tanyakan apa saja tentang catatanmu',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'API key disimpan di secure storage. Jangan kirim data pribadi atau rahasia ke layanan AI.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final color = isUser
        ? Theme.of(context).colorScheme.primaryContainer
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(message.text.isEmpty ? '...' : message.text),
      ),
    );
  }
}
