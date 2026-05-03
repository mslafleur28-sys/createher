import "dart:convert";

import "package:createher/models/avatar_appearance.dart";
import "package:createher/models/dream_girl_profile.dart";
import "package:createher/models/memory_item.dart";
import "package:createher/models/personality_profile.dart";
import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";

/// Persists [DreamGirlProfile] locally so Ready Player Me URLs and sliders survive restarts.
abstract final class ProfileStorage {
  static const _key = "createher.profile.v1";

  static Future<DreamGirlProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return _decode(map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> persist(DreamGirlProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_encode(profile)));
    } catch (_) {}
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }

  static Map<String, dynamic> _encode(DreamGirlProfile p) {
    final a = p.appearance;
    final pers = p.personality;
    return {
      "appearance": {
        "skinTone": a.skinTone,
        "eyeColor": _colorToArgb(a.eyeColor),
        "hairColor": _colorToArgb(a.hairColor),
        "hairLength": a.hairLength,
        "bodyType": a.bodyType,
        "breastSize": a.breastSize,
        "waistSize": a.waistSize,
        "hipSize": a.hipSize,
        "height": a.height,
        "muscleTone": a.muscleTone,
      },
      "personality": pers.toJson(),
      "pregeneratedLabel": p.pregeneratedLabel,
      "readyPlayerMeGlbUrl": p.readyPlayerMeGlbUrl,
      if (p.defaultAvatarMoodKey != null && p.defaultAvatarMoodKey!.isNotEmpty)
        "defaultAvatarMoodKey": p.defaultAvatarMoodKey,
      if (p.memoryVault.isNotEmpty)
        "memoryVault": p.memoryVault.map((m) => m.toJson()).toList(),
    };
  }

  static DreamGirlProfile _decode(Map<String, dynamic> j) {
    final appMap = j["appearance"];
    final persMap = j["personality"];
    AvatarAppearance appearance;
    PersonalityProfile personality;
    if (appMap is Map<String, dynamic>) {
      appearance = AvatarAppearance(
        skinTone: (appMap["skinTone"] as num?)?.toDouble() ?? 0.45,
        eyeColor: _colorFromArgb((appMap["eyeColor"] as num?)?.toInt() ?? 0xFF4A3728),
        hairColor: _colorFromArgb((appMap["hairColor"] as num?)?.toInt() ?? 0xFF3D2314),
        hairLength: (appMap["hairLength"] as num?)?.toDouble() ?? 0.55,
        bodyType: (appMap["bodyType"] as num?)?.toDouble() ?? 0.5,
        breastSize: (appMap["breastSize"] as num?)?.toDouble() ?? 0.5,
        waistSize: (appMap["waistSize"] as num?)?.toDouble() ?? 0.5,
        hipSize: (appMap["hipSize"] as num?)?.toDouble() ?? 0.5,
        height: (appMap["height"] as num?)?.toDouble() ?? 0.55,
        muscleTone: (appMap["muscleTone"] as num?)?.toDouble() ?? 0.35,
      );
    } else {
      appearance = AvatarAppearance.initial();
    }
    if (persMap is Map<String, dynamic>) {
      personality = PersonalityProfile(
        warmth: (persMap["warmth"] as num?)?.toDouble() ?? 0.5,
        assertiveness: (persMap["assertiveness"] as num?)?.toDouble() ?? 0.5,
        playfulness: (persMap["playfulness"] as num?)?.toDouble() ?? 0.5,
        empathy: (persMap["empathy"] as num?)?.toDouble() ?? 0.5,
        openness: (persMap["openness"] as num?)?.toDouble() ?? 0.5,
        stability: (persMap["stability"] as num?)?.toDouble() ?? 0.5,
        curiosity: (persMap["curiosity"] as num?)?.toDouble() ?? 0.5,
        romanticIntensity:
            (persMap["romanticIntensity"] as num?)?.toDouble() ?? 0.5,
      );
    } else {
      personality = PersonalityProfile.neutral();
    }
    final label = j["pregeneratedLabel"] as String?;
    final rpm = j["readyPlayerMeGlbUrl"] as String?;
    final mood = j["defaultAvatarMoodKey"] as String?;
    final memRaw = j["memoryVault"];
    List<MemoryItem> memories = const [];
    if (memRaw is List<dynamic>) {
      memories = memRaw
          .whereType<Map<String, dynamic>>()
          .map(MemoryItem.fromJson)
          .where((m) => m.id.isNotEmpty)
          .toList();
    }
    return DreamGirlProfile(
      appearance: appearance,
      personality: personality,
      pregeneratedLabel: label,
      readyPlayerMeGlbUrl: rpm,
      defaultAvatarMoodKey:
          (mood != null && mood.isNotEmpty) ? mood : null,
      memoryVault: memories,
    );
  }

  static int _colorToArgb(Color c) =>
      (c.a * 255.0).round() << 24 |
      (c.r * 255.0).round() << 16 |
      (c.g * 255.0).round() << 8 |
      (c.b * 255.0).round();

  static Color _colorFromArgb(int v) => Color(v);
}
