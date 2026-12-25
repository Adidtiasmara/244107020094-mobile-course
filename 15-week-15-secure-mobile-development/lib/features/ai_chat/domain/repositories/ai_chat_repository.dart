import '../entities/chat_message.dart';

/// Contract for the AI chat data source.
///
/// The domain knows nothing about HTTP, Gemini, or secure storage. Those details
/// live in the data implementation and are injected through Riverpod.
abstract interface class AiChatRepository {
  Stream<String> streamAnswer({required List<ChatMessage> history});

  Future<void> saveApiKey(String key);

  Future<bool> hasApiKey();

  Future<void> deleteApiKey();
}
