/// A single entry in the shared Memory Vault (text note or image reference).
class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.title,
    this.text,
    this.imageUrl,
    this.source,
  });

  final String id;
  final MemoryItemKind kind;
  final DateTime createdAt;

  /// Short label shown in lists (optional).
  final String? title;

  /// Body copy for [MemoryItemKind.text], or caption for images.
  final String? text;

  /// HTTPS (or app-resolvable) image URL for [MemoryItemKind.image].
  final String? imageUrl;

  /// e.g. `admin` when pushed from the operator dashboard.
  final String? source;

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "kind": kind.name,
      "createdAt": createdAt.toUtc().toIso8601String(),
      if (title != null && title!.isNotEmpty) "title": title,
      if (text != null && text!.isNotEmpty) "text": text,
      if (imageUrl != null && imageUrl!.isNotEmpty) "imageUrl": imageUrl,
      if (source != null && source!.isNotEmpty) "source": source,
    };
  }

  factory MemoryItem.fromJson(Map<String, dynamic> j) {
    final kindStr = j["kind"] as String? ?? "text";
    final kind = MemoryItemKind.values.firstWhere(
      (k) => k.name == kindStr,
      orElse: () => MemoryItemKind.text,
    );
    final createdRaw = j["createdAt"] as String?;
    return MemoryItem(
      id: j["id"] as String? ?? "",
      kind: kind,
      createdAt: createdRaw != null
          ? DateTime.tryParse(createdRaw)?.toLocal() ?? DateTime.now()
          : DateTime.now(),
      title: j["title"] as String?,
      text: j["text"] as String?,
      imageUrl: j["imageUrl"] as String?,
      source: j["source"] as String?,
    );
  }

  /// Payload from server WebSocket / REST (`memory.push`).
  factory MemoryItem.fromServerMap(Map<String, dynamic> j) {
    return MemoryItem.fromJson(j);
  }
}

enum MemoryItemKind {
  text,
  image,
}
