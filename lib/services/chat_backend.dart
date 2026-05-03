import "package:createher/models/chat_message.dart";
import "package:createher/models/conversation.dart";

/// Chat inbox + threads — implemented locally or via the CreateHER server.
abstract class ChatBackend {
  Stream<void> get onChanged;

  List<Conversation> get conversations;

  List<ChatMessage> messagesFor(String conversationId);

  bool isTyping(String conversationId);

  void sendText(String conversationId, String text);

  void sendHeart(String conversationId);

  void markRead(String conversationId);
}
