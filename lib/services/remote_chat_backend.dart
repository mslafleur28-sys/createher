import "dart:async";
import "dart:convert";
import "dart:math";

import "package:createher/config/api_config.dart";
import "package:createher/models/chat_message.dart";
import "package:createher/models/conversation.dart";
import "package:createher/models/memory_item.dart";
import "package:createher/services/chat_backend.dart";
import "package:createher/state/avatar_animation_commands.dart";
import "package:createher/state/profile_session.dart";
import "package:http/http.dart" as http;
import "package:shared_preferences/shared_preferences.dart";
import "package:web_socket_channel/web_socket_channel.dart";

/// Live inbox backed by `/server` — companion replies come from operators only.
class RemoteChatBackend implements ChatBackend {
  RemoteChatBackend._({
    required SharedPreferences prefs,
    required String token,
  })  : _prefs = prefs,
        _token = token;

  static const _kDeviceId = "createher_device_id";
  static const _kToken = "createher_api_token";

  final SharedPreferences _prefs;
  String _token;
  final _updates = StreamController<void>.broadcast();

  final Map<String, List<ChatMessage>> _messages = {};
  List<Conversation> _conversations = [];

  StreamSubscription<dynamic>? _wsSub;

  static Future<RemoteChatBackend> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    var deviceId = prefs.getString(_kDeviceId);
    if (deviceId == null || deviceId.isEmpty) {
      deviceId =
          "${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 30)}";
      await prefs.setString(_kDeviceId, deviceId);
    }

    final backend = RemoteChatBackend._(
      prefs: prefs,
      token: prefs.getString(_kToken) ?? "",
    );

    await backend._registerOrRefreshToken(deviceId);
    await backend._loadThreadsAndMessages();
    backend._connectWs();
    return backend;
  }

  Future<void> _registerOrRefreshToken(String deviceId) async {
    final res = await http.post(
      _uri("/api/v1/auth/device"),
      headers: _jsonHeaders(),
      body: jsonEncode({"deviceId": deviceId}),
    );
    _throwUnlessOk(res);
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    _token = map["token"] as String;
    await _prefs.setString(_kToken, _token);
  }

  Future<void> _loadThreadsAndMessages() async {
    final res = await http.get(
      _uri("/api/v1/conversations"),
      headers: _authHeaders(),
    );
    _throwUnlessOk(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final raw = body["conversations"] as List<dynamic>;
    _conversations =
        raw.map((e) => _conversationFromJson(e as Map<String, dynamic>)).toList();

    _messages.clear();
    for (final c in _conversations) {
      final mRes = await http.get(
        _uri("/api/v1/conversations/${c.id}/messages"),
        headers: _authHeaders(),
      );
      _throwUnlessOk(mRes);
      final mBody = jsonDecode(mRes.body) as Map<String, dynamic>;
      final list = mBody["messages"] as List<dynamic>;
      _messages[c.id] =
          list.map((e) => _messageFromJson(e as Map<String, dynamic>)).toList();
    }
    _emit();
  }

  void _connectWs() {
    _wsSub?.cancel();
    final base = Uri.parse(ApiConfig.baseUrl);
    final wsScheme = base.scheme == "https" ? "wss" : "ws";
    final wsUri = Uri(
      scheme: wsScheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: "/api/v1/stream",
      queryParameters: {"token": _token},
    );

    try {
      final ch = WebSocketChannel.connect(wsUri);
      _wsSub = ch.stream.listen(
        _onWsPayload,
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    Future<void>.delayed(const Duration(seconds: 4), () {
      if (_token.isEmpty) return;
      _connectWs();
    });
  }

  void _onWsPayload(dynamic raw) {
    if (raw is! String) return;
    Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final event = data["event"] as String?;
    if (event == "message.created") {
      final threadId = data["threadId"] as String?;
      final payload = data["message"];
      if (threadId == null || payload is! Map<String, dynamic>) return;
      _applyIncomingMessage(threadId, payload);
    } else if (event == "conversation.updated") {
      final conv = data["conversation"];
      if (conv is! Map<String, dynamic>) return;
      _patchConversation(_conversationFromJson(conv));
    } else if (event == "avatar.animation.play") {
      final moodKey = data["moodKey"];
      if (moodKey is String && moodKey.trim().isNotEmpty) {
        AvatarAnimationCommands.emit(moodKey.trim());
      }
    } else if (event == "memory.push") {
      final mem = data["memory"];
      if (mem is Map<String, dynamic>) {
        ProfileSession.instance.appendMemoryItem(MemoryItem.fromServerMap(mem));
      }
    }
  }

  void _applyIncomingMessage(String threadId, Map<String, dynamic> payload) {
    final msg = _messageFromJson(payload);
    final list = _messages.putIfAbsent(threadId, () => []);
    if (list.any((m) => m.id == msg.id)) {
      return;
    }
    list.add(msg);
    _emit();
  }

  void _patchConversation(Conversation next) {
    final idx = _conversations.indexWhere((c) => c.id == next.id);
    if (idx >= 0) {
      _conversations = [..._conversations]..[idx] = next;
    } else {
      _conversations = [..._conversations, next];
    }
    _emit();
  }

  @override
  Stream<void> get onChanged => _updates.stream;

  @override
  List<Conversation> get conversations => List.unmodifiable(_conversations);

  @override
  List<ChatMessage> messagesFor(String conversationId) {
    return List.unmodifiable(_messages[conversationId] ?? const []);
  }

  @override
  bool isTyping(String conversationId) => false;

  @override
  void sendText(String conversationId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _postMessage(conversationId, trimmed);
  }

  @override
  void sendHeart(String conversationId) {
    _postMessage(conversationId, "♥");
  }

  Future<void> _postMessage(String conversationId, String text) async {
    try {
      final res = await http.post(
        _uri("/api/v1/conversations/$conversationId/messages"),
        headers: _authHeaders(),
        body: jsonEncode({
          "text": text,
          "personalityDna": ProfileSession.instance.profile.personality.toJson(),
        }),
      );
      _throwUnlessOk(res);
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final payload = body["message"] as Map<String, dynamic>;
      _applyIncomingMessage(conversationId, payload);
    } catch (_) {
      _emit();
    }
  }

  @override
  void markRead(String conversationId) {
    _conversations = _conversations
        .map(
          (c) => c.id == conversationId ? _withUnread(c, 0) : c,
        )
        .toList();
    _emit();

    http
        .post(
          _uri("/api/v1/conversations/$conversationId/read"),
          headers: _authHeaders(),
        )
        .then((res) {
          if (res.statusCode >= 200 && res.statusCode < 300) {
            return;
          }
        })
        .catchError((_) {});
  }

  Conversation _withUnread(Conversation c, int n) {
    return Conversation(
      id: c.id,
      title: c.title,
      avatarLetter: c.avatarLetter,
      lastPreview: c.lastPreview,
      lastMessageAt: c.lastMessageAt,
      unreadCount: n,
      humanOnline: c.humanOnline,
    );
  }

  void _emit() {
    if (!_updates.isClosed) _updates.add(null);
  }

  Uri _uri(String path) => Uri.parse(ApiConfig.baseUrl).resolve(path);

  Map<String, String> _jsonHeaders() => {
        "Content-Type": "application/json",
      };

  Map<String, String> _authHeaders() => {
        ..._jsonHeaders(),
        "Authorization": "Bearer $_token",
      };

  void _throwUnlessOk(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    throw Exception("HTTP ${res.statusCode}: ${res.body}");
  }

  Conversation _conversationFromJson(Map<String, dynamic> j) {
    return Conversation(
      id: j["id"] as String,
      title: j["title"] as String,
      avatarLetter: j["avatarLetter"] as String,
      lastPreview: j["lastPreview"] as String,
      lastMessageAt: DateTime.parse(j["lastMessageAt"] as String),
      unreadCount: (j["unreadCount"] as num).toInt(),
      humanOnline: _jsonBool(j["humanOnline"]),
    );
  }

  ChatMessage _messageFromJson(Map<String, dynamic> j) {
    return ChatMessage(
      id: j["id"] as String,
      text: j["text"] as String,
      sentAt: DateTime.parse(j["sentAt"] as String),
      isFromUser: _jsonBool(j["isFromUser"]),
      isHumanBacked: _jsonBool(j["isHumanBacked"]),
    );
  }

  static bool _jsonBool(dynamic v) => v == true || v == 1;
}
