import "dart:async";
import "dart:math";

import "package:createher/models/chat_message.dart";
import "package:createher/models/conversation.dart";
import "package:createher/services/chat_backend.dart";

/// Offline demo: scripted replies (same behavior as the original prototype).
class LocalChatBackend implements ChatBackend {
  LocalChatBackend() {
    _seed();
  }

  final _random = Random();
  final _updates = StreamController<void>.broadcast();

  String _newId() =>
      "${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1 << 20)}";

  final Map<String, List<ChatMessage>> _messages = {};
  final Map<String, bool> _typing = {};
  late List<Conversation> _conversations;

  @override
  Stream<void> get onChanged => _updates.stream;

  @override
  List<Conversation> get conversations => List.unmodifiable(_conversations);

  @override
  List<ChatMessage> messagesFor(String conversationId) {
    return List.unmodifiable(_messages[conversationId] ?? const []);
  }

  @override
  bool isTyping(String conversationId) => _typing[conversationId] ?? false;

  @override
  void sendText(String conversationId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _append(
      conversationId,
      ChatMessage(
        id: _newId(),
        text: trimmed,
        sentAt: DateTime.now(),
        isFromUser: true,
      ),
    );
    _scheduleReply(conversationId);
  }

  @override
  void sendHeart(String conversationId) {
    _append(
      conversationId,
      ChatMessage(
        id: _newId(),
        text: "♥",
        sentAt: DateTime.now(),
        isFromUser: true,
      ),
    );
    _scheduleReply(conversationId, heart: true);
  }

  @override
  void markRead(String conversationId) {
    _conversations = _conversations
        .map(
          (c) => c.id == conversationId ? _withUnread(c, 0) : c,
        )
        .toList();
    _emit();
  }

  void _emit() {
    if (!_updates.isClosed) {
      _updates.add(null);
    }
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

  void _setTyping(String conversationId, bool value) {
    _typing[conversationId] = value;
    _emit();
  }

  void _append(String conversationId, ChatMessage message) {
    final list = _messages.putIfAbsent(conversationId, () => []);
    list.add(message);
    _bumpConversationPreview(conversationId, message);
    _emit();
  }

  void _bumpConversationPreview(String conversationId, ChatMessage message) {
    _conversations = _conversations.map((c) {
      if (c.id != conversationId) {
        return c;
      }
      final unread = message.isFromUser ? c.unreadCount : c.unreadCount + 1;
      return Conversation(
        id: c.id,
        title: c.title,
        avatarLetter: c.avatarLetter,
        lastPreview: message.text,
        lastMessageAt: message.sentAt,
        unreadCount: unread,
        humanOnline: c.humanOnline,
      );
    }).toList();
  }

  void _scheduleReply(String conversationId, {bool heart = false}) {
    _setTyping(conversationId, true);
    final delayMs = 700 + _random.nextInt(1100);
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      _setTyping(conversationId, false);
      final reply = _pickReply(heart);
      _append(
        conversationId,
        ChatMessage(
          id: _newId(),
          text: reply,
          sentAt: DateTime.now(),
          isFromUser: false,
          isHumanBacked: true,
        ),
      );
    });
  }

  String _pickReply(bool heart) {
    if (heart) {
      const opts = [
        "That made my day — thank you. ♥",
        "Sending one right back to you.",
        "You're sweet. A real human just saw that. ♥",
      ];
      return opts[_random.nextInt(opts.length)];
    }
    const opts = [
      "I'm here with you — a real person is guiding this moment.",
      "That makes sense. Tell me more?",
      "I felt that. What would help most right now?",
      "I'm typing this live for you — you're not alone in this chat.",
      "Let's take it one step at a time. What's on your mind?",
    ];
    return opts[_random.nextInt(opts.length)];
  }

  void _seed() {
    final now = DateTime.now();
    _conversations = [
      Conversation(
        id: "ava",
        title: "Ava",
        avatarLetter: "A",
        lastPreview: "Hey — I'm here when you're ready.",
        lastMessageAt: now.subtract(const Duration(minutes: 12)),
        unreadCount: 2,
        humanOnline: true,
      ),
      Conversation(
        id: "jules",
        title: "Jules",
        avatarLetter: "J",
        lastPreview: "Human online — want to pick up where we left off?",
        lastMessageAt: now.subtract(const Duration(hours: 1, minutes: 4)),
        unreadCount: 0,
        humanOnline: true,
      ),
      Conversation(
        id: "mina",
        title: "Mina",
        avatarLetter: "M",
        lastPreview: "♥",
        lastMessageAt: now.subtract(const Duration(days: 1)),
        unreadCount: 1,
        humanOnline: false,
      ),
    ];

    _messages["ava"] = [
      ChatMessage(
        id: _newId(),
        text: "Hey — I'm here when you're ready.",
        sentAt: now.subtract(const Duration(minutes: 14)),
        isFromUser: false,
        isHumanBacked: true,
      ),
      ChatMessage(
        id: _newId(),
        text: "I had a rough afternoon.",
        sentAt: now.subtract(const Duration(minutes: 13)),
        isFromUser: true,
      ),
      ChatMessage(
        id: _newId(),
        text:
            "I'm with you. A real human is here too — take your time.",
        sentAt: now.subtract(const Duration(minutes: 12)),
        isFromUser: false,
        isHumanBacked: true,
      ),
    ];

    _messages["jules"] = [
      ChatMessage(
        id: _newId(),
        text: "Human online — want to pick up where we left off?",
        sentAt: now.subtract(const Duration(hours: 1, minutes: 4)),
        isFromUser: false,
        isHumanBacked: true,
      ),
    ];

    _messages["mina"] = [
      ChatMessage(
        id: _newId(),
        text: "Thinking of you today.",
        sentAt: now.subtract(const Duration(days: 1, minutes: 30)),
        isFromUser: false,
        isHumanBacked: true,
      ),
      ChatMessage(
        id: _newId(),
        text: "♥",
        sentAt: now.subtract(const Duration(days: 1)),
        isFromUser: false,
        isHumanBacked: true,
      ),
    ];
  }
}
