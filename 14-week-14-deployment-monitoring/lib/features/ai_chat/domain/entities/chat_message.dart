/// A single message exchanged with the AI assistant.
class ChatMessage {
  const ChatMessage({required this.role, required this.text});

  const ChatMessage.user(String text) : this(role: ChatRole.user, text: text);

  const ChatMessage.model(String text) : this(role: ChatRole.model, text: text);

  final ChatRole role;
  final String text;
}

enum ChatRole { user, model }
