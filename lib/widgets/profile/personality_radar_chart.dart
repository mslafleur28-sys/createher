import "dart:math" as math;

import "package:createher/models/personality_profile.dart";
import "package:flutter/material.dart";

/// Spider / radar chart for [PersonalityProfile] trait scores (0–1 per axis).
class PersonalityRadarChart extends StatelessWidget {
  const PersonalityRadarChart({
    super.key,
    required this.personality,
  });

  final PersonalityProfile personality;

  static const List<String> _labels = [
    "Warmth",
    "Assertiveness",
    "Playfulness",
    "Empathy",
    "Openness",
    "Stability",
    "Curiosity",
    "Romantic",
  ];

  List<double> get _values => [
        personality.warmth,
        personality.assertiveness,
        personality.playfulness,
        personality.empathy,
        personality.openness,
        personality.stability,
        personality.curiosity,
        personality.romanticIntensity,
      ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall ??
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w500);

    return LayoutBuilder(
      builder: (context, constraints) {
        final mq = MediaQuery.sizeOf(context);
        final widthBudget = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : mq.width;
        final side = math.min(
          widthBudget,
          math.min(340.0, mq.shortestSide * 0.94),
        );

        return Center(
          child: SizedBox(
            width: side,
            height: side,
            child: CustomPaint(
              painter: _PersonalityRadarPainter(
                values: _values,
                labels: _labels,
                fillColor: scheme.primary.withValues(alpha: 0.26),
                strokeColor: scheme.primary,
                gridColor: scheme.outline.withValues(alpha: 0.4),
                labelColor:
                    Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.88),
                labelStyle: labelStyle,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PersonalityRadarPainter extends CustomPainter {
  _PersonalityRadarPainter({
    required this.values,
    required this.labels,
    required this.fillColor,
    required this.strokeColor,
    required this.gridColor,
    required this.labelColor,
    required this.labelStyle,
  });

  final List<double> values;
  final List<String> labels;
  final Color fillColor;
  final Color strokeColor;
  final Color gridColor;
  final Color labelColor;
  final TextStyle labelStyle;

  static const double _labelMargin = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final n = values.length;
    if (n == 0 || labels.length != n) return;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final maxR = math.min(cx, cy) - _labelMargin;

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var step = 1; step <= 4; step++) {
      final t = step / 4.0;
      _strokePolygon(canvas, center, maxR * t, n, gridPaint);
    }

    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final end = center + Offset(math.cos(a), math.sin(a)) * maxR;
      canvas.drawLine(center, end, gridPaint);
    }

    final dataPath = Path();
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final v = values[i].clamp(0.0, 1.0);
      final p = center + Offset(math.cos(a), math.sin(a)) * maxR * v;
      if (i == 0) {
        dataPath.moveTo(p.dx, p.dy);
      } else {
        dataPath.lineTo(p.dx, p.dy);
      }
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: labelStyle.copyWith(color: labelColor),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 76);

      final labelRadius = maxR + 18;
      final anchor = center + Offset(math.cos(a), math.sin(a)) * labelRadius;
      final offset = Offset(
        anchor.dx - tp.width / 2,
        anchor.dy - tp.height / 2,
      );
      tp.paint(canvas, offset);
    }
  }

  double _angle(int i, int n) => -math.pi / 2 + 2 * math.pi * i / n;

  void _strokePolygon(Canvas canvas, Offset c, double r, int n, Paint paint) {
    final path = Path();
    for (var i = 0; i < n; i++) {
      final a = _angle(i, n);
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PersonalityRadarPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.labelStyle != labelStyle ||
        !_listEq(oldDelegate.values, values);
  }

  bool _listEq(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 1e-6) return false;
    }
    return true;
  }
}
