import "package:flutter/material.dart";

/// Normalized 0–1 sliders for body shaping (hook up to your renderer later).
class AvatarAppearance {
  const AvatarAppearance({
    required this.skinTone,
    required this.eyeColor,
    required this.hairColor,
    required this.hairLength,
    required this.bodyType,
    required this.breastSize,
    required this.waistSize,
    required this.hipSize,
    required this.height,
    required this.muscleTone,
  });

  factory AvatarAppearance.initial() {
    return const AvatarAppearance(
      skinTone: 0.45,
      eyeColor: Color(0xFF4A3728),
      hairColor: Color(0xFF3D2314),
      hairLength: 0.55,
      bodyType: 0.5,
      breastSize: 0.5,
      waistSize: 0.5,
      hipSize: 0.5,
      height: 0.55,
      muscleTone: 0.35,
    );
  }

  /// Skin tone as blend position (0 cool/fair → 1 deep warm); map to palettes in UI.
  final double skinTone;
  final Color eyeColor;
  final Color hairColor;
  final double hairLength;
  final double bodyType;
  final double breastSize;
  final double waistSize;
  final double hipSize;
  final double height;
  final double muscleTone;

  AvatarAppearance copyWith({
    double? skinTone,
    Color? eyeColor,
    Color? hairColor,
    double? hairLength,
    double? bodyType,
    double? breastSize,
    double? waistSize,
    double? hipSize,
    double? height,
    double? muscleTone,
  }) {
    return AvatarAppearance(
      skinTone: skinTone ?? this.skinTone,
      eyeColor: eyeColor ?? this.eyeColor,
      hairColor: hairColor ?? this.hairColor,
      hairLength: hairLength ?? this.hairLength,
      bodyType: bodyType ?? this.bodyType,
      breastSize: breastSize ?? this.breastSize,
      waistSize: waistSize ?? this.waistSize,
      hipSize: hipSize ?? this.hipSize,
      height: height ?? this.height,
      muscleTone: muscleTone ?? this.muscleTone,
    );
  }
}
