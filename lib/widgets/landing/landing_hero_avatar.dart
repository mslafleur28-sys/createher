import "package:createher/core/assets.dart";
import "package:createher/core/theme/app_colors.dart";
import "package:flutter/material.dart";

/// Large circular hero portrait with thin glowing pink ring (reference layout).
class LandingHeroAvatar extends StatelessWidget {
  const LandingHeroAvatar({
    super.key,
    this.diameter = 168,
    this.portraitNetworkUrl,
  });

  final double diameter;

  /// Ready Player Me thumbnail (`.png`) when the user has exported an avatar.
  final String? portraitNetworkUrl;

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
            child: _portraitImage(context),
          ),
        ),
      ),
    );
  }

  Widget _portraitImage(BuildContext context) {
    Widget fallback() {
      return Image.asset(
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
      );
    }

    final url = portraitNetworkUrl;
    if (url == null || url.isEmpty) {
      return fallback();
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.high,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: SizedBox(
            width: diameter * 0.28,
            height: diameter * 0.28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accentPink.withValues(alpha: 0.85),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => fallback(),
    );
  }
}
