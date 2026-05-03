import "package:createher/config/api_config.dart";
import "package:createher/services/chat_backend.dart";
import "package:createher/services/local_chat_backend.dart";
import "package:createher/services/remote_chat_backend.dart";

/// Global chat backend — call [initialize] from `main()` before `runApp`.
class ChatService {
  ChatService._();

  static ChatBackend? _backend;

  static ChatBackend get instance {
    final b = _backend;
    if (b == null) {
      throw StateError(
        "ChatService not initialized. Call await ChatService.initialize() before runApp.",
      );
    }
    return b;
  }

  static Future<void> initialize() async {
    if (_backend != null) return;
    _backend = ApiConfig.useRemoteBackend
        ? await RemoteChatBackend.bootstrap()
        : LocalChatBackend();
  }
}
