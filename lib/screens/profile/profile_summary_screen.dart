import "package:createher/screens/home/home_screen.dart";
import "package:createher/screens/memory/memory_vault_screen.dart";
import "package:createher/state/profile_session.dart";
import "package:createher/widgets/profile/personality_radar_chart.dart";
import "package:flutter/material.dart";

class ProfileSummaryScreen extends StatelessWidget {
  const ProfileSummaryScreen({super.key});

  static const routeName = "/profile";

  @override
  Widget build(BuildContext context) {
    final profile = ProfileSession.instance.profile;
    final p = profile.personality;
    final label = profile.pregeneratedLabel;

    final thumb = profile.readyPlayerMeThumbnailUrl;

    return Scaffold(
      appBar: AppBar(title: const Text("She’s ready")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            "Personality DNA Map",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          PersonalityRadarChart(personality: p),
          const SizedBox(height: 24),
          if (thumb != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  thumb,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                "Silhouette: $label",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          Text(
            "Appearance (snapshot)",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (profile.readyPlayerMeGlbUrl != null) ...[
            const SizedBox(height: 8),
            Text(
              "Ready Player Me model linked (GLB).",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            "Skin blend ${profile.appearance.skinTone.toStringAsFixed(2)} · "
            "Hair length ${profile.appearance.hairLength.toStringAsFixed(2)} · "
            "Body ${profile.appearance.bodyType.toStringAsFixed(2)} · "
            "Breast ${profile.appearance.breastSize.toStringAsFixed(2)} · "
            "Waist ${profile.appearance.waistSize.toStringAsFixed(2)} · "
            "Hips ${profile.appearance.hipSize.toStringAsFixed(2)} · "
            "Height ${profile.appearance.height.toStringAsFixed(2)} · "
            "Muscle ${profile.appearance.muscleTone.toStringAsFixed(2)}",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Text(
            "Trait breakdown",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _traitBar(context, "Warmth", p.warmth),
          _traitBar(context, "Assertiveness", p.assertiveness),
          _traitBar(context, "Playfulness", p.playfulness),
          _traitBar(context, "Empathy", p.empathy),
          _traitBar(context, "Openness", p.openness),
          _traitBar(context, "Stability", p.stability),
          _traitBar(context, "Curiosity", p.curiosity),
          _traitBar(context, "Romantic intensity", p.romanticIntensity),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed(MemoryVaultScreen.routeName);
            },
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text("Open memory vault"),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () {
              ProfileSession.instance.reset();
              Navigator.of(context).pushNamedAndRemoveUntil(
                HomeScreen.routeName,
                (r) => false,
              );
            },
            child: const Text("Start over"),
          ),
        ],
      ),
    );
  }

  Widget _traitBar(BuildContext context, String label, double value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleSmall),
              Text(value.toStringAsFixed(2)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
