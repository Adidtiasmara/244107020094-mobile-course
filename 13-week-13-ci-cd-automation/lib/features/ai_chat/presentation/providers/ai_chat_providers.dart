import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/failures.dart';
import '../../data/repositories/gemini_chat_repository.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/usecases/send_chat_message.dart';

final aiChatRepositoryProvider = Provider<AiChatRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return GeminiChatRepository(
    client: client,
    storage: const FlutterSecureStorage(),
  );
});

final sendChatMessageProvider = Provider<SendChatMessage>((ref) {
  return SendChatMessage(ref.watch(aiChatRepositoryProvider));
});

class ChatState {
  const ChatState({
    required this.messages,
    required this.isSending,
    this.error,
    this.usedFallback = false,
  });

  const ChatState.initial() : this(messages: const [], isSending: false);

  final List<ChatMessage> messages;
  final bool isSending;
  final String? error;
  final bool usedFallback;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    String? error,
    bool? usedFallback,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      error: error,
      usedFallback: usedFallback ?? this.usedFallback,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  static const maxHistoryMessages = 12;

  @override
  ChatState build() => const ChatState.initial();

  Future<void> send(String question) async {
    final text = question.trim();
    if (text.isEmpty || state.isSending) return;

    final history = _boundedHistory([
      ...state.messages,
      ChatMessage.user(text),
    ], maxHistoryMessages - 1);
    final messages = [...history, const ChatMessage.model('')];
    state = state.copyWith(
      messages: messages,
      isSending: true,
      error: null,
      usedFallback: false,
    );

    try {
      final response = StringBuffer();
      await for (final chunk
          in ref.read(sendChatMessageProvider).call(history: history)) {
        response.write(chunk);
        _updateLastMessage(response.toString());
      }
      if (response.isEmpty) {
        throw const NetworkFailure('AI tidak mengirimkan jawaban.');
      }
      state = state.copyWith(isSending: false, error: null);
    } on Failure catch (failure) {
      _useFallback(text, failure.message);
    } catch (_) {
      _useFallback(text, 'Layanan AI sedang tidak tersedia.');
    }
  }

  List<ChatMessage> _boundedHistory(List<ChatMessage> messages, int limit) {
    if (messages.length <= limit) return messages;
    return messages.sublist(messages.length - limit);
  }

  void clearConversation() {
    state = const ChatState.initial();
  }

  void _updateLastMessage(String text) {
    if (state.messages.isEmpty) return;
    final updated = [...state.messages];
    updated[updated.length - 1] = ChatMessage.model(text);
    state = state.copyWith(messages: updated, isSending: true, error: null);
  }

  void _useFallback(String question, String error) {
    final fallback = _fallbackAnswer(question);
    final updated = [...state.messages];
    if (updated.isNotEmpty) {
      updated[updated.length - 1] = ChatMessage.model(fallback);
    }
    state = state.copyWith(
      messages: updated,
      isSending: false,
      error: error,
      usedFallback: true,
    );
  }

  String _fallbackAnswer(String question) {
    final normalized = question.toLowerCase();
    if (normalized.contains('halo') || normalized.contains('hai')) {
      return 'Halo! Saya tetap bisa menemani Anda, tetapi layanan AI belum terhubung.';
    }
    return 'Mode fallback aktif. Atur API key melalui ikon kunci, lalu coba kirim pertanyaan ini lagi.';
  }
}

final aiChatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);
