import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

/// Soft pink organic blobs behind role dashboards (design 3).
class CodexSoftBackground extends StatelessWidget {
  const CodexSoftBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final base = dark ? AppColors.darkBackground : const Color(0xFFFFF7FB);

    return ColoredBox(
      color: base,
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -40,
            child: _Blob(
              size: 220,
              color: AppColors.brand.withValues(alpha: dark ? 0.18 : 0.14),
            ),
          ),
          Positioned(
            top: 40,
            left: -60,
            child: _Blob(
              size: 180,
              color: const Color(0xFFF9A8D4).withValues(alpha: dark ? 0.12 : 0.28),
            ),
          ),
          Positioned(
            top: 120,
            right: 40,
            child: _Blob(
              size: 90,
              color: AppColors.brand.withValues(alpha: dark ? 0.1 : 0.1),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color,
              blurRadius: size * 0.35,
              spreadRadius: size * 0.08,
            ),
          ],
        ),
      ),
    );
  }
}
