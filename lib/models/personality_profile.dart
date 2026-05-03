/// Aggregated personality from the questionnaire (0–1 per axis).
/// Wire these into dialogue / behavior systems later.
class PersonalityProfile {
  const PersonalityProfile({
    required this.warmth,
    required this.assertiveness,
    required this.playfulness,
    required this.empathy,
    required this.openness,
    required this.stability,
    required this.curiosity,
    required this.romanticIntensity,
  });

  factory PersonalityProfile.neutral() {
    return const PersonalityProfile(
      warmth: 0.5,
      assertiveness: 0.5,
      playfulness: 0.5,
      empathy: 0.5,
      openness: 0.5,
      stability: 0.5,
      curiosity: 0.5,
      romanticIntensity: 0.5,
    );
  }

  final double warmth;
  final double assertiveness;
  final double playfulness;
  final double empathy;
  final double openness;
  final double stability;
  final double curiosity;
  final double romanticIntensity;

  /// Same keys as [ProfileStorage] / server `personalityDna` payloads.
  Map<String, dynamic> toJson() => {
        "warmth": warmth,
        "assertiveness": assertiveness,
        "playfulness": playfulness,
        "empathy": empathy,
        "openness": openness,
        "stability": stability,
        "curiosity": curiosity,
        "romanticIntensity": romanticIntensity,
      };

  PersonalityProfile copyWith({
    double? warmth,
    double? assertiveness,
    double? playfulness,
    double? empathy,
    double? openness,
    double? stability,
    double? curiosity,
    double? romanticIntensity,
  }) {
    return PersonalityProfile(
      warmth: warmth ?? this.warmth,
      assertiveness: assertiveness ?? this.assertiveness,
      playfulness: playfulness ?? this.playfulness,
      empathy: empathy ?? this.empathy,
      openness: openness ?? this.openness,
      stability: stability ?? this.stability,
      curiosity: curiosity ?? this.curiosity,
      romanticIntensity: romanticIntensity ?? this.romanticIntensity,
    );
  }
}
