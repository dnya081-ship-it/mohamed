import 'package:flutter/material.dart';

/// Soft S-wave across the top of the navy login panel.
class SignInWaveClipper extends CustomClipper<Path> {
  const SignInWaveClipper({this.flatten = 0});

  final double flatten;

  @override
  Path getClip(Size size) {
    final t = flatten.clamp(0.0, 1.0);
    final h = (1 - t) * 56.0;
    final w = size.width;

    // Right edge ends high (low Y) so the navy climbs on the right.
    final path = Path()
      ..moveTo(0, h * 0.88)
      ..cubicTo(
        w * 0.18,
        h * 0.22,
        w * 0.34,
        h * 0.08,
        w * 0.50,
        h * 0.48,
      )
      ..cubicTo(
        w * 0.66,
        h * 0.88,
        w * 0.82,
        h * 0.12,
        w,
        h * 0.06,
      )
      ..lineTo(w, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant SignInWaveClipper oldClipper) {
    return oldClipper.flatten != flatten;
  }
}
