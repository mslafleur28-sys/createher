import "package:createher/core/assets.dart";
import "package:createher/models/avatar_appearance.dart";
import "package:createher/screens/avatar/ready_player_me_avatar_screen.dart";
import "package:createher/screens/personality/personality_test_screen.dart";
import "package:createher/state/profile_session.dart";
import "package:flutter/material.dart";

class AvatarCustomizationScreen extends StatefulWidget {
  const AvatarCustomizationScreen({super.key});

  static const routeName = "/avatar";

  @override
  State<AvatarCustomizationScreen> createState() =>
      _AvatarCustomizationScreenState();
}

class _AvatarCustomizationScreenState extends State<AvatarCustomizationScreen> {
  late AvatarAppearance _a;

  @override
  void initState() {
    super.initState();
    _a = ProfileSession.instance.profile.appearance;
  }

  void _persistAndContinue() {
    final p = ProfileSession.instance.profile;
    ProfileSession.instance.profile =
        p.copyWith(appearance: _a, pregeneratedLabel: null);
    Navigator.of(context).pushNamed(PersonalityTestScreen.routeName);
  }

  Future<void> _openReadyPlayerMe() async {
    final url = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const ReadyPlayerMeAvatarScreen(),
      ),
    );
    if (!mounted || url == null || url.isEmpty) return;
    final p = ProfileSession.instance.profile;
    ProfileSession.instance.profile =
        p.copyWith(readyPlayerMeGlbUrl: url, pregeneratedLabel: null);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Avatar saved — portrait updates below.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text("Her look")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _persistAndContinue,
        icon: const Icon(Icons.arrow_forward),
        label: const Text("Personality"),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: [
          Text(
            "Fine-tune her appearance",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            "Sliders drive your config — the portrait shows the realistic style we’re targeting.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 20),
          _previewCard(context),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _openReadyPlayerMe,
            icon: const Icon(Icons.threed_rotation_rounded),
            label: const Text("Build 3D avatar (Ready Player Me)"),
          ),
          if (ProfileSession.instance.profile.readyPlayerMeGlbUrl != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () {
                final p = ProfileSession.instance.profile;
                ProfileSession.instance.profile = p.copyWith(
                  clearReadyPlayerMeGlbUrl: true,
                );
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Removed linked Ready Player Me avatar."),
                  ),
                );
              },
              icon: const Icon(Icons.link_off_rounded),
              label: const Text("Remove linked 3D avatar"),
            ),
          ],
          const SizedBox(height: 20),
          _slider(
            label: "Skin tone blend",
            value: _a.skinTone,
            onChanged: (v) => setState(() => _a = _a.copyWith(skinTone: v)),
          ),
          _colorRow(
            context,
            title: "Eyes",
            color: _a.eyeColor,
            onPick: (c) => setState(() => _a = _a.copyWith(eyeColor: c)),
          ),
          _colorRow(
            context,
            title: "Hair",
            color: _a.hairColor,
            onPick: (c) => setState(() => _a = _a.copyWith(hairColor: c)),
          ),
          _slider(
            label: "Hair length",
            value: _a.hairLength,
            onChanged: (v) => setState(() => _a = _a.copyWith(hairLength: v)),
          ),
          _slider(
            label: "Body type",
            value: _a.bodyType,
            onChanged: (v) => setState(() => _a = _a.copyWith(bodyType: v)),
          ),
          _slider(
            label: "Breast size",
            value: _a.breastSize,
            onChanged: (v) => setState(() => _a = _a.copyWith(breastSize: v)),
          ),
          _slider(
            label: "Waist",
            value: _a.waistSize,
            onChanged: (v) => setState(() => _a = _a.copyWith(waistSize: v)),
          ),
          _slider(
            label: "Hips",
            value: _a.hipSize,
            onChanged: (v) => setState(() => _a = _a.copyWith(hipSize: v)),
          ),
          _slider(
            label: "Height",
            value: _a.height,
            onChanged: (v) => setState(() => _a = _a.copyWith(height: v)),
          ),
          _slider(
            label: "Muscle tone",
            value: _a.muscleTone,
            onChanged: (v) => setState(() => _a = _a.copyWith(muscleTone: v)),
          ),
        ],
      ),
    );
  }

  Widget _previewCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: _previewFace(context, scheme),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ProfileSession.instance.profile.readyPlayerMeGlbUrl != null
                        ? "Ready Player Me"
                        : "Example look",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ProfileSession.instance.profile.readyPlayerMeGlbUrl != null
                        ? "Thumbnail from your exported avatar. Sliders still "
                            "apply for your app profile."
                        : "Your exports can match this fidelity — sliders map "
                            "to your renderer.",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              scheme.onSurface.withValues(alpha: 0.65),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewFace(BuildContext context, ColorScheme scheme) {
    final thumb =
        ProfileSession.instance.profile.readyPlayerMeThumbnailUrl;
    if (thumb != null && thumb.isNotEmpty) {
      return Image.network(
        thumb,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => Image.asset(
          CreateHerAssets.exampleAvatar,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    return Image.asset(
      CreateHerAssets.exampleAvatar,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
          Slider(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _colorRow(
    BuildContext context, {
    required String title,
    required Color color,
    required ValueChanged<Color> onPick,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
          GestureDetector(
            onTap: () async {
              final picked = await showDialog<Color>(
                context: context,
                builder: (ctx) {
                  return SimpleDialog(
                    title: Text("Pick $title"),
                    children: [
                      for (final c in _swatches)
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, c),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black26),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text("Use this shade"),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              );
              if (picked != null) {
                onPick(picked);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black26),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _swatches = <Color>[
  Color(0xFF0D0D0D),
  Color(0xFF3D2314),
  Color(0xFF5C4033),
  Color(0xFF4A3728),
  Color(0xFF2E4057),
  Color(0xFF3D5C5C),
  Color(0xFF6B4423),
  Color(0xFF8B0000),
  Color(0xFFB8860B),
  Color(0xFF2F4F4F),
];
