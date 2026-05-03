import "package:createher/models/avatar_appearance.dart";
import "package:createher/models/memory_item.dart";
import "package:createher/models/personality_profile.dart";

class DreamGirlProfile {
  const DreamGirlProfile({
    required this.appearance,
    required this.personality,
    this.pregeneratedLabel,
    this.readyPlayerMeGlbUrl,
    this.defaultAvatarMoodKey,
    this.memoryVault = const [],
  });

  factory DreamGirlProfile.empty() {
    return DreamGirlProfile(
      appearance: AvatarAppearance.initial(),
      personality: PersonalityProfile.neutral(),
    );
  }

  final AvatarAppearance appearance;
  final PersonalityProfile personality;

  /// Shared memories (local + pushed from operator tools).
  final List<MemoryItem> memoryVault;

  /// Set when the user picks a random stock silhouette name (optional).
  final String? pregeneratedLabel;

  /// Exported model URL from Ready Player Me (typically `.glb` on models.readyplayer.me).
  final String? readyPlayerMeGlbUrl;

  /// Default RPM mood (`v1.avatar.animation.play`) restored after restarts.
  final String? defaultAvatarMoodKey;

  /// RPM serves a PNG thumbnail when the `.glb` path is rewritten to `.png`.
  String? get readyPlayerMeThumbnailUrl {
    final glb = readyPlayerMeGlbUrl;
    if (glb == null || glb.isEmpty) return null;
    final uri = Uri.tryParse(glb);
    if (uri == null) return null;
    final seg = uri.pathSegments;
    if (seg.isEmpty) return null;
    final last = seg.last.toLowerCase();
    if (!last.endsWith(".glb")) return null;
    final baseName = seg.last.substring(0, seg.last.length - 4);
    final newSegments = [...seg.sublist(0, seg.length - 1), "$baseName.png"];
    return uri.replace(pathSegments: newSegments).toString();
  }

  DreamGirlProfile copyWith({
    AvatarAppearance? appearance,
    PersonalityProfile? personality,
    String? pregeneratedLabel,
    String? readyPlayerMeGlbUrl,
    bool clearReadyPlayerMeGlbUrl = false,
    String? defaultAvatarMoodKey,
    bool clearDefaultAvatarMoodKey = false,
    List<MemoryItem>? memoryVault,
  }) {
    return DreamGirlProfile(
      appearance: appearance ?? this.appearance,
      personality: personality ?? this.personality,
      pregeneratedLabel: pregeneratedLabel ?? this.pregeneratedLabel,
      readyPlayerMeGlbUrl: clearReadyPlayerMeGlbUrl
          ? null
          : (readyPlayerMeGlbUrl ?? this.readyPlayerMeGlbUrl),
      defaultAvatarMoodKey: clearDefaultAvatarMoodKey
          ? null
          : (defaultAvatarMoodKey ?? this.defaultAvatarMoodKey),
      memoryVault: memoryVault ?? this.memoryVault,
    );
  }
}
