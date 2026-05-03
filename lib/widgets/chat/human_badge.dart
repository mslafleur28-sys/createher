import "package:createher/core/theme/app_colors.dart";
import "package:flutter/material.dart";

/// Small pill: human-backed indicator on bubbles / rows.
class HumanBackedBadge extends StatelessWidget {
  const HumanBackedBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.accentPink.withValues(alpha: 0.2),
          border: Border.all(
            color: AppColors.accentPink.withValues(alpha: 0.55),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified, size: 11, color: AppColors.accentPink),
            SizedBox(width: 3),
            Text(
              "Human",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.accentPink,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.accentPink.withValues(alpha: 0.18),
        border: Border.all(
          color: AppColors.accentPink.withValues(alpha: 0.5),
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite, size: 14, color: AppColors.accentPink),
          SizedBox(width: 6),
          Text(
            "Human-backed",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.accentPink,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulsing pink glow behind avatars / badges.
class PulsingHumanRing extends StatefulWidget {
  const PulsingHumanRing({super.key, required this.child, this.size = 52});

  final Widget child;
  final double size;

  @override
  State<PulsingHumanRing> createState() => _PulsingHumanRingState();
}

class _PulsingHumanRingState extends State<PulsingHumanRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = 0.45 + 0.55 * Curves.easeInOut.transform(_c.value);
        return Container(
          width: widget.size + 8,
          height: widget.size + 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.humanPulse.withValues(alpha: 0.35 * t),
                blurRadius: 14 * t,
                spreadRadius: 2 * t,
              ),
            ],
          ),
          child: Center(child: widget.child),
        );
      },
    );
  }
}

class HumanOnlineRow extends StatelessWidget {
  const HumanOnlineRow({super.key, this.dense = false});

  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dense ? 7 : 8,
          height: dense ? 7 : 8,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.onlineGreen,
            boxShadow: [
              BoxShadow(
                color: AppColors.onlineGreen,
                blurRadius: 6,
                spreadRadius: 0.5,
              ),
            ],
          ),
        ),
        SizedBox(width: dense ? 5 : 6),
        Text(
          "Human online",
          style: TextStyle(
            fontSize: dense ? 11 : 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary.withValues(alpha: 0.92),
          ),
        ),
      ],
    );
  }
}
