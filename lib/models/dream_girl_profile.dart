import "package:createher/models/avatar_appearance.dart";
import "package:createher/models/personality_profile.dart";

class DreamGirlProfile {
  const DreamGirlProfile({
    required this.appearance,
    required this.personality,
    this.pregeneratedLabel,
    this.readyPlayerMeGlbUrl,
  });

  factory DreamGirlProfile.empty() {
    return DreamGirlProfile(
      appearance: AvatarAppearance.initial(),
      personality: PersonalityProfile.neutral(),
    );
  }

  final AvatarAppearance appearance;
  final PersonalityProfile personality;

  /// Set when the user picks a random stock silhouette name (optional).
  final String? pregeneratedLabel;

  /// Exported model URL from Ready Player Me (typically `.glb` on models.readyplayer.me).
  final String? readyPlayerMeGlbUrl;

  /// RPM serves a PNG thumbnail when the `.glb` URL is rewritten to `.png`.
  String? get readyPlayerMeThumbnailUrl {
    final glb = readyPlayerMeGlbUrl;
    if (glb == null || glb.isEmpty) return null;
    final lower = glb.toLowerCase();
    if (!lower.endsWith(".glb")) return null;
    return "${glb.substring(0, glb.length - 4)}.png";
  }

  DreamGirlProfile copyWith({
    AvatarAppearance? appearance,
    PersonalityProfile? personality,
    String? pregeneratedLabel,
    String? readyPlayerMeGlbUrl,
    bool clearReadyPlayerMeGlbUrl = false,
  }) {
    return DreamGirlProfile(
      appearance: appearance ?? this.appearance,
      personality: personality ?? this.personality,
      pregeneratedLabel: pregeneratedLabel ?? this.pregeneratedLabel,
      readyPlayerMeGlbUrl: clearReadyPlayerMeGlbUrl
          ? null
          : (readyPlayerMeGlbUrl ?? this.readyPlayerMeGlbUrl),
    );
  }
}
