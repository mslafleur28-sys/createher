import "package:createher/models/personality_profile.dart";

enum PersonalityAxis {
  warmth,
  assertiveness,
  playfulness,
  empathy,
  openness,
  stability,
  curiosity,
  romanticIntensity,
}

class PersonalityQuestion {
  const PersonalityQuestion({
    required this.id,
    required this.prompt,
    required this.axis,
    required this.lowLabel,
    required this.highLabel,
  });

  final String id;
  final String prompt;
  final PersonalityAxis axis;
  final String lowLabel;
  final String highLabel;
}

/// 24 questions → stable averages per axis (each axis touched 3×).
abstract final class PersonalityQuestions {
  static const List<PersonalityQuestion> all = [
    PersonalityQuestion(
      id: "q1",
      prompt:
          "When you’ve had a long day, how should she greet you first thing?",
      axis: PersonalityAxis.warmth,
      lowLabel: "Give me space first",
      highLabel: "Soft, affectionate welcome",
    ),
    PersonalityQuestion(
      id: "q2",
      prompt: "If plans suddenly change, her default reaction is…",
      axis: PersonalityAxis.stability,
      lowLabel: "Visibly stressed",
      highLabel: "Rolls with it calmly",
    ),
    PersonalityQuestion(
      id: "q3",
      prompt: "In a playful moment, she’s more likely to…",
      axis: PersonalityAxis.playfulness,
      lowLabel: "Keep it subtle",
      highLabel: "Tease and banter openly",
    ),
    PersonalityQuestion(
      id: "q4",
      prompt: "When you share something vulnerable, she…",
      axis: PersonalityAxis.empathy,
      lowLabel: "Offers quick fixes",
      highLabel: "Listens and validates first",
    ),
    PersonalityQuestion(
      id: "q5",
      prompt: "Trying an unfamiliar restaurant / hobby together sounds…",
      axis: PersonalityAxis.openness,
      lowLabel: "Better stick to favorites",
      highLabel: "Exciting — let’s go",
    ),
    PersonalityQuestion(
      id: "q6",
      prompt: "If someone is rude to you in public, she…",
      axis: PersonalityAxis.assertiveness,
      lowLabel: "Stays diplomatic",
      highLabel: "Speaks up firmly",
    ),
    PersonalityQuestion(
      id: "q7",
      prompt: "Romantic gestures from her should feel…",
      axis: PersonalityAxis.romanticIntensity,
      lowLabel: "Grounded and simple",
      highLabel: "Sweeping and expressive",
    ),
    PersonalityQuestion(
      id: "q8",
      prompt: "She learns about your inner world mostly by…",
      axis: PersonalityAxis.curiosity,
      lowLabel: "Waiting until you offer",
      highLabel: "Asking thoughtful questions",
    ),
    PersonalityQuestion(
      id: "q9",
      prompt: "After a disagreement, she tends to…",
      axis: PersonalityAxis.warmth,
      lowLabel: "Need time before reconnecting",
      highLabel: "Reach out to repair quickly",
    ),
    PersonalityQuestion(
      id: "q10",
      prompt: "Her sense of humor skews…",
      axis: PersonalityAxis.playfulness,
      lowLabel: "Dry / minimal",
      highLabel: "Silly and expressive",
    ),
    PersonalityQuestion(
      id: "q11",
      prompt: "When you’re quiet, she assumes…",
      axis: PersonalityAxis.empathy,
      lowLabel: "You want solitude",
      highLabel: "You might need gentle checking-in",
    ),
    PersonalityQuestion(
      id: "q12",
      prompt: "Surprises (gifts, trips) are…",
      axis: PersonalityAxis.openness,
      lowLabel: "Nice but rare",
      highLabel: "A regular delight",
    ),
    PersonalityQuestion(
      id: "q13",
      prompt: "She sets boundaries by…",
      axis: PersonalityAxis.assertiveness,
      lowLabel: "Hinting gently",
      highLabel: "Stating them clearly",
    ),
    PersonalityQuestion(
      id: "q14",
      prompt: "Her baseline mood day-to-day is…",
      axis: PersonalityAxis.stability,
      lowLabel: "Sensitive to swings",
      highLabel: "Even and steady",
    ),
    PersonalityQuestion(
      id: "q15",
      prompt: "Physical affection in public should be…",
      axis: PersonalityAxis.romanticIntensity,
      lowLabel: "Private only",
      highLabel: "Natural when it feels right",
    ),
    PersonalityQuestion(
      id: "q16",
      prompt: "She shows interest in your hobbies by…",
      axis: PersonalityAxis.curiosity,
      lowLabel: "Cheering from the sidelines",
      highLabel: "Learning enough to join in",
    ),
    PersonalityQuestion(
      id: "q17",
      prompt: "When you’re sick, she…",
      axis: PersonalityAxis.warmth,
      lowLabel: "Respects your independence",
      highLabel: "Nurtures actively",
    ),
    PersonalityQuestion(
      id: "q18",
      prompt: "Competitive games between you two should feel…",
      axis: PersonalityAxis.playfulness,
      lowLabel: "Low-stakes",
      highLabel: "Playfully intense",
    ),
    PersonalityQuestion(
      id: "q19",
      prompt: "If you cancel last minute, she…",
      axis: PersonalityAxis.empathy,
      lowLabel: "Needs reassurance why",
      highLabel: "Trusts you had a reason",
    ),
    PersonalityQuestion(
      id: "q20",
      prompt: "New people in your shared social life…",
      axis: PersonalityAxis.openness,
      lowLabel: "Take time to warm up to",
      highLabel: "She’s quick to welcome",
    ),
    PersonalityQuestion(
      id: "q21",
      prompt: "When she wants something in the relationship, she…",
      axis: PersonalityAxis.assertiveness,
      lowLabel: "Hopes you’ll notice",
      highLabel: "Names it directly",
    ),
    PersonalityQuestion(
      id: "q22",
      prompt: "Stress from work spills into home…",
      axis: PersonalityAxis.stability,
      lowLabel: "Often",
      highLabel: "Rarely — she compartmentalizes well",
    ),
    PersonalityQuestion(
      id: "q23",
      prompt: "Anniversary energy should be…",
      axis: PersonalityAxis.romanticIntensity,
      lowLabel: "Cozy and low-key",
      highLabel: "Memorable and elevated",
    ),
    PersonalityQuestion(
      id: "q24",
      prompt: "She deepens emotional intimacy by…",
      axis: PersonalityAxis.curiosity,
      lowLabel: "Letting time do the work",
      highLabel: "Inviting deeper conversations",
    ),
  ];

  static PersonalityProfile buildProfile(Map<String, double> answersByQuestionId) {
    final buckets = <PersonalityAxis, List<double>>{};
    for (final axis in PersonalityAxis.values) {
      buckets[axis] = [];
    }
    for (final q in all) {
      final v = answersByQuestionId[q.id];
      if (v != null) {
        buckets[q.axis]!.add(v.clamp(0.0, 1.0));
      }
    }
    double avg(PersonalityAxis a) {
      final xs = buckets[a]!;
      if (xs.isEmpty) {
        return 0.5;
      }
      return xs.reduce((x, y) => x + y) / xs.length;
    }
    return PersonalityProfile(
      warmth: avg(PersonalityAxis.warmth),
      assertiveness: avg(PersonalityAxis.assertiveness),
      playfulness: avg(PersonalityAxis.playfulness),
      empathy: avg(PersonalityAxis.empathy),
      openness: avg(PersonalityAxis.openness),
      stability: avg(PersonalityAxis.stability),
      curiosity: avg(PersonalityAxis.curiosity),
      romanticIntensity: avg(PersonalityAxis.romanticIntensity),
    );
  }
}
