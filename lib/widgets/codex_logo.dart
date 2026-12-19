import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_assets.dart';
import 'package:usermanager/core/constants/app_constants.dart';

/// Official Codex wordmark.
///
/// Use [hero] on Splash + Login so the shared tag `codex_logo` can fly.
class CodexLogo extends StatelessWidget {
  const CodexLogo({
    super.key,
    this.height = 42,
    this.hero = false,
    this.animated = false,
  });

  final double height;
  final bool hero;

  /// When true, plays [AppAssets.splashLogo] (animated WebP).
  final bool animated;

  /// Matches cleaned `images/logo.png` bounds (transparent RGBA).
  static const aspectRatio = 905 / 258; // cleaned transparent logo.png

  @override
  Widget build(BuildContext context) {
    final width = height * aspectRatio;
    final logo = SizedBox(
      height: height,
      width: width,
      child: Image.asset(
        animated ? AppAssets.splashLogo : AppAssets.logo,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        // Medium sampling keeps edges crisp without oversharpening fringe.
        filterQuality: FilterQuality.medium,
        isAntiAlias: true,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => ColoredBox(
          color: Colors.transparent,
          child: Icon(Icons.broken_image_outlined, size: height * 0.55),
        ),
      ),
    );

    if (!hero) return logo;

    return Hero(
      tag: AppConstants.logoHeroTag,
      createRectTween: (begin, end) {
        return MaterialRectArcTween(begin: begin, end: end);
      },
      child: Material(type: MaterialType.transparency, child: logo),
    );
  }
}
