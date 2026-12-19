import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

/// Reusable CODEX ambient backdrop: white/dark base + faint brand geometry.
///
/// Paint is static and [IgnorePointer], so it never affects scroll or taps.
class CodexAmbientBackground extends StatelessWidget {
  const CodexAmbientBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final base = AppColors.canvas(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: CodexAmbientPainter(
                  base: base,
                  brand: AppColors.brand,
                  isDark: dark,
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Soft network / org-flow motifs in translucent brand ink.
class CodexAmbientPainter extends CustomPainter {
  const CodexAmbientPainter({
    required this.base,
    required this.brand,
    required this.isDark,
  });

  final Color base;
  final Color brand;
  final bool isDark;

  double get _wash => isDark ? 0.07 : 0.045;
  double get _line => isDark ? 0.09 : 0.055;
  double get _node => isDark ? 0.12 : 0.07;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);

    final w = size.width;
    final h = size.height;

    // Soft brand orbs (very low opacity).
    _orb(canvas, Offset(w * 0.92, h * 0.08), w * 0.42, _wash);
    _orb(canvas, Offset(w * -0.05, h * 0.72), w * 0.38, _wash * 0.85);
    _orb(canvas, Offset(w * 0.78, h * 0.88), w * 0.22, _wash * 0.7);

    final linePaint = Paint()
      ..color = brand.withValues(alpha: _line)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Flowing arcs — process / workflow metaphor.
    final arcA = Path()
      ..moveTo(w * 0.05, h * 0.22)
      ..cubicTo(
        w * 0.28,
        h * 0.08,
        w * 0.55,
        h * 0.18,
        w * 0.72,
        h * 0.12,
      );
    canvas.drawPath(arcA, linePaint);

    final arcB = Path()
      ..moveTo(w * 0.12, h * 0.95)
      ..cubicTo(
        w * 0.35,
        h * 0.78,
        w * 0.62,
        h * 0.92,
        w * 0.95,
        h * 0.7,
      );
    canvas.drawPath(arcB, linePaint..strokeWidth = 1);

    // Lightweight org-network nodes (admin / departments).
    final nodes = <Offset>[
      Offset(w * 0.18, h * 0.38),
      Offset(w * 0.34, h * 0.48),
      Offset(w * 0.22, h * 0.58),
      Offset(w * 0.82, h * 0.42),
      Offset(w * 0.7, h * 0.52),
      Offset(w * 0.88, h * 0.55),
    ];

    final edgePaint = Paint()
      ..color = brand.withValues(alpha: _line * 0.75)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    void edge(int a, int b) => canvas.drawLine(nodes[a], nodes[b], edgePaint);

    edge(0, 1);
    edge(1, 2);
    edge(0, 2);
    edge(3, 4);
    edge(4, 5);
    edge(3, 5);

    final nodePaint = Paint()
      ..color = brand.withValues(alpha: _node)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final ringPaint = Paint()
      ..color = brand.withValues(alpha: _line)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true;

    for (final n in nodes) {
      canvas.drawCircle(n, 3.2, nodePaint);
      canvas.drawCircle(n, 7.5, ringPaint);
    }

    // Faint structure grid marks (tech / dashboard).
    final tick = Paint()
      ..color = brand.withValues(alpha: _line * 0.45)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 3; i++) {
      final y = h * (0.3 + i * 0.12);
      canvas.drawLine(Offset(w * 0.06, y), Offset(w * 0.11, y), tick);
      canvas.drawLine(Offset(w * 0.89, y), Offset(w * 0.94, y), tick);
    }

    // Soft chevron hint (hierarchy) top-start.
    final chevron = Path()
      ..moveTo(w * 0.08, h * 0.14)
      ..lineTo(w * 0.14, h * 0.11)
      ..lineTo(w * 0.2, h * 0.14);
    canvas.drawPath(
      chevron,
      Paint()
        ..color = brand.withValues(alpha: _line * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void _orb(Canvas canvas, Offset center, double radius, double alpha) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          brand.withValues(alpha: alpha),
          brand.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CodexAmbientPainter oldDelegate) {
    return oldDelegate.base != base ||
        oldDelegate.brand != brand ||
        oldDelegate.isDark != isDark;
  }
}

/// Convenience: wraps [body] for AppBar screens without changing their layout.
class CodexAmbientScaffoldBody extends StatelessWidget {
  const CodexAmbientScaffoldBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CodexAmbientBackground(child: child);
  }
}