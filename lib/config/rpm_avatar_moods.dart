/// Mood keys sent with RPM Frame API `v1.avatar.animation.play` (`data.animation`).
/// Names must match assets supported by your Ready Player Me animation setup.
abstract final class RpmAvatarMoods {
  static const List<RpmAvatarMoodOption> options = [
    RpmAvatarMoodOption(key: "idle", label: "Idle"),
    RpmAvatarMoodOption(key: "happy", label: "Happy"),
    RpmAvatarMoodOption(key: "wave", label: "Wave"),
    RpmAvatarMoodOption(key: "dance", label: "Dance"),
  ];

  static bool isAllowed(String key) =>
      options.any((o) => o.key == key);
}

final class RpmAvatarMoodOption {
  const RpmAvatarMoodOption({required this.key, required this.label});

  final String key;
  final String label;
}
