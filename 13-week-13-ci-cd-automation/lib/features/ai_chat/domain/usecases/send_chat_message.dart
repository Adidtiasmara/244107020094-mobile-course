import '../../../../core/failures.dart';
import '../entities/chat_message.dart';
import '../repositories/ai_chat_repository.dart';

/// Sends a conversation to the AI repository after validating the latest input.
class SendChatMessage {
  const SendChatMessage(this._repository);

  final AiChatRepository _repository;

  Stream<String> call({required List<ChatMessage> history}) {
    if (history.isEmpty || history.last.role != ChatRole.user) {
      return Stream.error(
        const ValidationFailure('Pertanyaan pengguna belum tersedia.'),
      );
    }
    if (history.last.text.trim().isEmpty) {
      return Stream.error(
        const ValidationFailure('Pertanyaan tidak boleh kosong.'),
      );
    }
    return _repository.streamAnswer(history: history);
  }
}
