import "package:createher/core/theme/app_colors.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

/// "create" in white + "HER" in accent pink (#FF6B9D), matching reference branding.
class CreateHerWordmark extends StatelessWidget {
  const CreateHerWordmark({
    super.key,
    this.fontSize = 24,
    this.letterSpacing = 0.2,
    this.height = 1.1,
  });

  final double fontSize;
  final double letterSpacing;
  final double height;

  @override
  Widget build(BuildContext context) {
    final base = GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: letterSpacing,
      height: height,
      color: AppColors.textPrimary,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: "create",
            style: base,
          ),
          TextSpan(
            text: "HER",
            style: base.copyWith(
              color: AppColors.accentPink,
              fontWeight: FontWeight.w800,
              letterSpacing: letterSpacing + 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class CreateHerLogoMark extends StatelessWidget {
  const CreateHerLogoMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentPink,
            AppColors.accentPink.withValues(alpha: 0.65),
            const Color(0xFF9B6BFF),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPink.withValues(alpha: 0.45),
            blurRadius: 12,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Icon(
        Icons.blur_circular_rounded,
        color: Colors.white.withValues(alpha: 0.95),
        size: size * 0.55,
      ),
    );
  }
}
