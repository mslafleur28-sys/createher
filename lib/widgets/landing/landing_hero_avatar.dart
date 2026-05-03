import "package:createher/core/assets.dart";
import "package:createher/core/theme/app_colors.dart";
import "package:flutter/material.dart";

/// Large circular hero portrait with thin glowing pink ring (reference layout).
class LandingHeroAvatar extends StatelessWidget {
  const LandingHeroAvatar({super.key, this.diameter = 168});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter + 28,
      height: diameter + 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPink.withValues(alpha: 0.55),
            blurRadius: 28,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: AppColors.accentPink.withValues(alpha: 0.25),
            blurRadius: 48,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.accentPink.withValues(alpha: 0.95),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(3),
        child: ClipOval(
          child: SizedBox(
            width: diameter,
            height: diameter,
            child: Image.asset(
              CreateHerAssets.exampleAvatar,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(
                  color: AppColors.gradientBottom,
                  child: Icon(
                    Icons.person_rounded,
                    size: diameter * 0.42,
                    color: AppColors.textPrimary.withValues(alpha: 0.88),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
