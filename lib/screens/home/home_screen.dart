import "package:createher/screens/avatar/avatar_customization_screen.dart";
import "package:createher/screens/quick_start/quick_random_screen.dart";
import "package:createher/state/profile_session.dart";
import "package:flutter/material.dart";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = "/home";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("CreateHER")),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            "Begin your story",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            "Design her look, shape how she feels, then meet who she becomes.",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.75),
                ),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () {
              ProfileSession.instance.reset();
              Navigator.of(context).pushNamed(AvatarCustomizationScreen.routeName);
            },
            icon: const Icon(Icons.face_retouching_natural),
            label: const Text("Design her appearance"),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              ProfileSession.instance.reset();
              Navigator.of(context).pushNamed(QuickRandomScreen.routeName);
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text("Surprise me — random look"),
          ),
        ],
      ),
    );
  }
}
