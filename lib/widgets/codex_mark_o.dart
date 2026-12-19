import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

/// Crisp vector CODEX “O” mark (ring + map-pin counter).
class CodexMarkO extends StatelessWidget {
  const CodexMarkO({
    super.key,
    this.size = 96,
    this.color = AppColors.brand,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CodexMarkOPainter(color: color),
      ),
    );
  }
}

class _CodexMarkOPainter extends CustomPainter {
  _CodexMarkOPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final c = Offset(size.width / 2, size.height / 2);
    final outerR = s * 0.48;

    // Outer disc.
    final outer = Path()..addOval(Rect.fromCircle(center: c, radius: outerR));

    // Pin / teardrop counter: round head near center, tip touching bottom of ring.
    final headR = outerR * 0.42;
    final headCenter = Offset(c.dx, c.dy - outerR * 0.06);
    final tip = Offset(c.dx, c.dy + outerR * 0.92);
    final shoulderY = headCenter.dy + headR * 0.55;
    final shoulderX = headR * 0.92;

    final counter = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        tip.dx + shoulderX * 0.35,
        tip.dy - (tip.dy - shoulderY) * 0.35,
        headCenter.dx + shoulderX,
        shoulderY,
        headCenter.dx + headR,
        headCenter.dy,
      )
      ..arcToPoint(
        Offset(headCenter.dx - headR, headCenter.dy),
        radius: Radius.circular(headR),
        clockwise: true,
        largeArc: true,
      )
      ..cubicTo(
        headCenter.dx - shoulderX,
        shoulderY,
        tip.dx - shoulderX * 0.35,
        tip.dy - (tip.dy - shoulderY) * 0.35,
        tip.dx,
        tip.dy,
      )
      ..close();

    final mark = Path.combine(PathOperation.difference, outer, counter);
    canvas.drawPath(
      mark,
      Paint()
        ..color = color
        ..isAntiAlias = true
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _CodexMarkOPainter oldDelegate) =>
      oldDelegate.color != color;
}
