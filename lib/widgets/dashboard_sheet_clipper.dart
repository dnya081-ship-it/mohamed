import 'package:flutter/material.dart';

/// Bottom-leading curve used by the Stitch navy dashboard header.
class DashboardHeaderClipper extends CustomClipper<Path> {
  const DashboardHeaderClipper({this.curveSize = 46});

  final double curveSize;

  @override
  Path getClip(Size size) {
    final curve = curveSize.clamp(0.0, size.width / 2);
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(curve, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - curve)
      ..close();
  }

  @override
  bool shouldReclip(covariant DashboardHeaderClipper oldClipper) {
    return oldClipper.curveSize != curveSize;
  }
}
