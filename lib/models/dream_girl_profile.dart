import "package:createher/models/avatar_appearance.dart";
import "package:createher/models/personality_profile.dart";

class DreamGirlProfile {
  const DreamGirlProfile({
    required this.appearance,
    required this.personality,
    this.pregeneratedLabel,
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

  DreamGirlProfile copyWith({
    AvatarAppearance? appearance,
    PersonalityProfile? personality,
    String? pregeneratedLabel,
  }) {
    return DreamGirlProfile(
      appearance: appearance ?? this.appearance,
      personality: personality ?? this.personality,
      pregeneratedLabel: pregeneratedLabel ?? this.pregeneratedLabel,
    );
  }
}
