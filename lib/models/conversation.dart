class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.avatarLetter,
    required this.lastPreview,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.humanOnline,
  });

  final String id;
  final String title;
  final String avatarLetter;
  final String lastPreview;
  final DateTime lastMessageAt;
  final int unreadCount;
  final bool humanOnline;
}
