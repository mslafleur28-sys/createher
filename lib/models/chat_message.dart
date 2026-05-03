class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.isFromUser,
    this.isHumanBacked = false,
  });

  final String id;
  final String text;
  final DateTime sentAt;
  final bool isFromUser;

  /// Shown on companion bubbles — always true for non-user in this app.
  final bool isHumanBacked;
}
