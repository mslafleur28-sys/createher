import "dart:math";

import "package:createher/data/pregenerated_avatars.dart";
import "package:createher/screens/personality/personality_test_screen.dart";
import "package:createher/state/profile_session.dart";
import "package:flutter/material.dart";

class QuickRandomScreen extends StatefulWidget {
  const QuickRandomScreen({super.key});

  static const routeName = "/quick-random";

  @override
  State<QuickRandomScreen> createState() => _QuickRandomScreenState();
}

class _QuickRandomScreenState extends State<QuickRandomScreen> {
  final _random = Random();
  late var _pick = PregeneratedAvatars.pickRandom(_random);
  late var _appearance = PregeneratedAvatars.rollAppearance(_random);

  void _reroll() {
    setState(() {
      _pick = PregeneratedAvatars.pickRandom(_random);
      _appearance = PregeneratedAvatars.rollAppearance(_random);
    });
  }

  void _continue() {
    final base = ProfileSession.instance.profile;
    ProfileSession.instance.profile = base.copyWith(
      appearance: _appearance,
      pregeneratedLabel: _pick.displayName,
      clearReadyPlayerMeGlbUrl: true,
    );
    Navigator.of(context).pushNamed(PersonalityTestScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text("Surprise me")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _continue,
        icon: const Icon(Icons.arrow_forward),
        label: const Text("Personality test"),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: [
          Text(
            "A name and a look — still yours to refine later.",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            "Stock names are labels only; appearance and behavior are not fixed until you finish the quiz.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(Icons.auto_awesome, color: scheme.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _pick.displayName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Randomized appearance • ${_appearance.skinTone.toStringAsFixed(2)} skin blend",
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurface.withValues(alpha: 0.65),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _reroll,
            icon: const Icon(Icons.casino_outlined),
            label: const Text("Reroll name & look"),
          ),
        ],
      ),
    );
  }
}
