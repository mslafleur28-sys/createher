import "dart:math";

import "package:createher/models/avatar_appearance.dart";
import "package:flutter/material.dart";

/// Stock “silhouette” entries: names only — traits are assigned when the user rolls or continues.
class PregeneratedAvatar {
  const PregeneratedAvatar({required this.id, required this.displayName});

  final String id;
  final String displayName;
}

abstract final class PregeneratedAvatars {
  static const List<PregeneratedAvatar> all = [
    PregeneratedAvatar(id: "eden", displayName: "Eden"),
    PregeneratedAvatar(id: "mara", displayName: "Mara"),
    PregeneratedAvatar(id: "sloane", displayName: "Sloane"),
    PregeneratedAvatar(id: "rivka", displayName: "Rivka"),
    PregeneratedAvatar(id: "nia", displayName: "Nia"),
    PregeneratedAvatar(id: "vesper", displayName: "Vesper"),
    PregeneratedAvatar(id: "camille", displayName: "Camille"),
    PregeneratedAvatar(id: "lucia", displayName: "Lucía"),
  ];

  static PregeneratedAvatar pickRandom(Random random) {
    return all[random.nextInt(all.length)];
  }

  /// Random appearance — no fixed “look” tied to [seed]; swap for asset-driven presets later.
  static AvatarAppearance rollAppearance(Random random) {
    Color pickEye() {
      const opts = [
        Color(0xFF2E4057),
        Color(0xFF4A3728),
        Color(0xFF6B4423),
        Color(0xFF3D5C5C),
        Color(0xFF8B6914),
      ];
      return opts[random.nextInt(opts.length)];
    }

    Color pickHair() {
      const opts = [
        Color(0xFF0D0D0D),
        Color(0xFF3D2314),
        Color(0xFF5C4033),
        Color(0xFFB8860B),
        Color(0xFF8B0000),
        Color(0xFF2F4F4F),
      ];
      return opts[random.nextInt(opts.length)];
    }

    double r() => random.nextDouble();

    return AvatarAppearance(
      skinTone: r(),
      eyeColor: pickEye(),
      hairColor: pickHair(),
      hairLength: r(),
      bodyType: r(),
      breastSize: r(),
      waistSize: r(),
      hipSize: r(),
      height: r(),
      muscleTone: r(),
    );
  }
}
