import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:usermanager/core/navigation/codex_nav_metrics.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/core/theme/app_colors.dart';

/// Frosted glass + CODEX brand liquid.
class LiquidGlassNavColors {
  const LiquidGlassNavColors._();

  static Color glass(BuildContext context) => AppColors.isDark(context)
      ? Colors.black.withValues(alpha: 0.42)
      : Colors.white.withValues(alpha: 0.78);

  static Color glassBorder(BuildContext context) => AppColors.isDark(context)
      ? Colors.white.withValues(alpha: 0.16)
      : const Color(0x66FFFFFF);

  static Color inactive(BuildContext context) =>
      AppColors.navInactiveOf(context);
}

/// Docked glass pill with a center bump around the FAB, plus a liquid blob
/// that morphs between tabs (wave + droplets).
class LiquidGlassNavBar extends StatefulWidget {
  const LiquidGlassNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.centerButton,
    this.barHeight = CodexNavMetrics.barHeight,
  });

  final List<NavDestination> items;
  final int index;
  final ValueChanged<int> onChanged;
  final Widget? centerButton;
  final double barHeight;

  @override
  State<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<LiquidGlassNavBar>
    with SingleTickerProviderStateMixin {
  /// Morph driver: lead stretches first, trail catches up, then soft settle.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    // Slightly shorter morph keeps identity while cutting frame cost.
    duration: const Duration(milliseconds: 720),
  );

  /// Leading edge → new tab (fluid bridge forms first).
  late final Animation<double> _lead = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.72, curve: Cubic(0.2, 0.05, 0.15, 1)),
  );

  /// Trailing edge → leaves old tab (catch-up / shrink).
  late final Animation<double> _trail = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.12, 0.88, curve: Cubic(0.33, 0.0, 0.2, 1)),
  );

  /// Elastic settle on the free surface after the mass arrives.
  late final Animation<double> _settle = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.72, 1.0, curve: Curves.easeOutBack),
  );

  late int _fromIndex;
  late int _toIndex;
  bool? _lastRtl;

  static const double _fabSize = 54;
  static const double _holePad = 5;
  static const double _wrapLip = 10;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.index;
    _toIndex = widget.index;
    _controller.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (_lastRtl != null && _lastRtl != rtl) {
      _fromIndex = widget.index;
      _toIndex = widget.index;
      _controller.value = 1;
    }
    _lastRtl = rtl;
  }

  @override
  void didUpdateWidget(covariant LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _fromIndex = oldWidget.index;
      _toIndex = widget.index;
      _controller
        ..value = 0
        ..forward();
    } else if (oldWidget.items.length != widget.items.length) {
      _fromIndex = widget.index;
      _toIndex = widget.index;
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Glass blur sigma — visual identity preserved, cheaper on constrained GPUs.
  static double _glassBlurSigma(BuildContext context) {
    final disableAnims = MediaQuery.disableAnimationsOf(context);
    if (disableAnims) return 6;
    if (kIsWeb) return 12;
    return 18;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) return const SizedBox.shrink();

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final visualOrder = _visualOrder(items.length, rtl: rtl);
    final mid = (items.length / 2).ceil();
    final leftCount = rtl ? items.length - mid : mid;
    final hasCenter = widget.centerButton != null;
    final dark = AppColors.isDark(context);

    final barH = widget.barHeight;
    final holeR = hasCenter ? (_fabSize / 2 + _holePad) : 0.0;
    final wrapR = hasCenter ? (holeR + _wrapLip) : 0.0;
    final topOverhang =
        hasCenter ? CodexNavMetrics.bumpOverhang : 0.0;
    final totalH = barH + topOverhang;
    final fabGap = hasCenter ? math.max(_fabSize + 36.0, holeR * 2 + 28) : 0.0;

    return Material(
      type: MaterialType.transparency,
      elevation: 0,
      color: Colors.transparent,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CodexNavMetrics.outerHorizontal,
            0,
            CodexNavMetrics.outerHorizontal,
            CodexNavMetrics.outerBottom,
          ),
          child: SizedBox(
            height: totalH,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                // FAB sits in the bump center (raised above pill midline).
                final fabCenter = Offset(
                  w / 2,
                  topOverhang + 10,
                );

                final glassTint = LiquidGlassNavColors.glass(context);
                final glassBorder = LiquidGlassNavColors.glassBorder(context);
                final highlight = Colors.white.withValues(
                  alpha: dark ? 0.16 : 0.75,
                );

                return Directionality(
                  textDirection: TextDirection.ltr,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CustomPaint(
                        size: Size(w, totalH),
                        painter: _NavShadowPainter(
                          barTop: topOverhang,
                          barHeight: barH,
                          wrapRadius: wrapR,
                          hasWrap: hasCenter,
                          brandGlow: AppColors.brand.withValues(
                            alpha: dark ? 0.18 : 0.08,
                          ),
                          depth: Colors.black.withValues(
                            alpha: dark ? 0.28 : 0.06,
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: ClipPath(
                          clipper: _DockedBarClipper(
                            barTop: topOverhang,
                            barHeight: barH,
                            wrapRadius: wrapR,
                            holeRadius: holeR,
                            hasWrap: hasCenter,
                          ),
                          child: BackdropFilter(
                            // Adaptive blur: keep Liquid Glass look, lower GPU cost.
                            filter: ImageFilter.blur(
                              sigmaX: _glassBlurSigma(context),
                              sigmaY: _glassBlurSigma(context),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: glassTint,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(
                                      alpha: dark ? 0.12 : 0.62,
                                    ),
                                    glassTint,
                                  ],
                                ),
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                      CustomPaint(
                        size: Size(w, totalH),
                        painter: _DockedGlassPainter(
                          color: Colors.transparent,
                          border: glassBorder,
                          highlight: highlight,
                          barTop: topOverhang,
                          barHeight: barH,
                          wrapRadius: wrapR,
                          holeRadius: holeR,
                          hasWrap: hasCenter,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: topOverhang,
                        height: barH,
                        // Keep liquid inside the glass channel (inner bounds).
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(barH / 2),
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              return CustomPaint(
                                painter: _LiquidMorphPainter(
                                  itemCount: items.length,
                                  visualOrder: List<int>.from(visualOrder),
                                  leftCount: leftCount,
                                  fromIndex: _fromIndex.clamp(
                                    0,
                                    items.length - 1,
                                  ),
                                  toIndex: _toIndex.clamp(
                                    0,
                                    items.length - 1,
                                  ),
                                  leadT: _lead.value,
                                  trailT: _trail.value,
                                  settleT: _settle.value,
                                  progress: _controller.value,
                                  isAnimating: _controller.isAnimating,
                                  hasCenterGap: hasCenter,
                                  fabGap: fabGap,
                                  fabLocalCenter: Offset(
                                    w / 2,
                                    fabCenter.dy - topOverhang,
                                  ),
                                  fabCutoutRadius: holeR,
                                ),
                                child: child,
                              );
                            },
                            child: Row(
                              children: [
                                for (var i = 0; i < leftCount; i++)
                                  _NavItem(
                                    destination: items[visualOrder[i]],
                                    selected:
                                        widget.index == visualOrder[i],
                                    onTap: () =>
                                        widget.onChanged(visualOrder[i]),
                                  ),
                                if (hasCenter) SizedBox(width: fabGap),
                                for (var i = leftCount;
                                    i < visualOrder.length;
                                    i++)
                                  _NavItem(
                                    destination: items[visualOrder[i]],
                                    selected:
                                        widget.index == visualOrder[i],
                                    onTap: () =>
                                        widget.onChanged(visualOrder[i]),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (hasCenter)
                        Positioned(
                          left: fabCenter.dx - _fabSize / 2,
                          top: fabCenter.dy - _fabSize / 2,
                          width: _fabSize,
                          height: _fabSize,
                          child: widget.centerButton!,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

List<int> _visualOrder(int itemCount, {required bool rtl}) {
  final mid = (itemCount / 2).ceil();
  if (!rtl) {
    return List<int>.generate(itemCount, (i) => i);
  }
  return [
    for (var i = itemCount - 1; i >= mid; i--) i,
    for (var i = mid - 1; i >= 0; i--) i,
  ];
}

/// Pill + circular bump rising above the center (reference dock shape).
Path _dockedOuter({
  required Size size,
  required double barTop,
  required double barHeight,
  required double wrapRadius,
  required bool hasWrap,
}) {
  final pill = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, barTop, size.width, barHeight),
        Radius.circular(barHeight / 2),
      ),
    );
  if (!hasWrap || wrapRadius <= 0) return pill;

  final bumpCenter = Offset(size.width / 2, barTop + 10);
  final bump = Path()
    ..addOval(Rect.fromCircle(center: bumpCenter, radius: wrapRadius));
  return Path.combine(PathOperation.union, pill, bump);
}

Path _dockedShell({
  required Size size,
  required double barTop,
  required double barHeight,
  required double wrapRadius,
  required double holeRadius,
  required bool hasWrap,
}) {
  final outer = _dockedOuter(
    size: size,
    barTop: barTop,
    barHeight: barHeight,
    wrapRadius: wrapRadius,
    hasWrap: hasWrap,
  );
  if (!hasWrap || holeRadius <= 0) return outer;
  final hole = Path()
    ..addOval(
      Rect.fromCircle(
        center: Offset(size.width / 2, barTop + 10),
        radius: holeRadius,
      ),
    );
  return Path.combine(PathOperation.difference, outer, hole);
}

class _DockedBarClipper extends CustomClipper<Path> {
  _DockedBarClipper({
    required this.barTop,
    required this.barHeight,
    required this.wrapRadius,
    required this.holeRadius,
    required this.hasWrap,
  });

  final double barTop;
  final double barHeight;
  final double wrapRadius;
  final double holeRadius;
  final bool hasWrap;

  @override
  Path getClip(Size size) => _dockedShell(
        size: size,
        barTop: barTop,
        barHeight: barHeight,
        wrapRadius: wrapRadius,
        holeRadius: holeRadius,
        hasWrap: hasWrap,
      );

  @override
  bool shouldReclip(covariant _DockedBarClipper old) =>
      old.barTop != barTop ||
      old.barHeight != barHeight ||
      old.wrapRadius != wrapRadius ||
      old.holeRadius != holeRadius ||
      old.hasWrap != hasWrap;
}

class _NavShadowPainter extends CustomPainter {
  _NavShadowPainter({
    required this.barTop,
    required this.barHeight,
    required this.wrapRadius,
    required this.hasWrap,
    required this.brandGlow,
    required this.depth,
  });

  final double barTop;
  final double barHeight;
  final double wrapRadius;
  final bool hasWrap;
  final Color brandGlow;
  final Color depth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _dockedOuter(
      size: size,
      barTop: barTop,
      barHeight: barHeight,
      wrapRadius: wrapRadius,
      hasWrap: hasWrap,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = brandGlow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = depth
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  @override
  bool shouldRepaint(covariant _NavShadowPainter old) =>
      old.barTop != barTop ||
      old.barHeight != barHeight ||
      old.wrapRadius != wrapRadius ||
      old.hasWrap != hasWrap ||
      old.brandGlow != brandGlow ||
      old.depth != depth;
}

class _DockedGlassPainter extends CustomPainter {
  _DockedGlassPainter({
    required this.color,
    required this.border,
    required this.highlight,
    required this.barTop,
    required this.barHeight,
    required this.wrapRadius,
    required this.holeRadius,
    required this.hasWrap,
  });

  final Color color;
  final Color border;
  final Color highlight;
  final double barTop;
  final double barHeight;
  final double wrapRadius;
  final double holeRadius;
  final bool hasWrap;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _dockedShell(
      size: size,
      barTop: barTop,
      barHeight: barHeight,
      wrapRadius: wrapRadius,
      holeRadius: holeRadius,
      hasWrap: hasWrap,
    );
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = border,
    );

    if (hasWrap && holeRadius > 0) {
      final c = Offset(size.width / 2, barTop + 10);
      // Soft concentric well rings (reference FAB halo).
      canvas.drawCircle(
        c,
        holeRadius + 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..color = AppColors.brand.withValues(alpha: 0.07)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        c,
        holeRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = border,
      );
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: holeRadius - 0.5),
        -math.pi * 0.95,
        math.pi * 0.7,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = highlight,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DockedGlassPainter old) =>
      old.color != color ||
      old.border != border ||
      old.highlight != highlight ||
      old.barTop != barTop ||
      old.barHeight != barHeight ||
      old.wrapRadius != wrapRadius ||
      old.holeRadius != holeRadius ||
      old.hasWrap != hasWrap;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inactive = LiquidGlassNavColors.inactive(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.brand.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                destination.icon,
                size: 20,
                color: selected ? Colors.white : inactive,
              ),
              const SizedBox(height: 2),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  height: 1.05,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? Colors.white : inactive,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-height reservoir on the active tab with morph S-curve + droplets.
/// The thin bottom waterline under inactive tabs is clipped away after morph.
class _LiquidMorphPainter extends CustomPainter {
  _LiquidMorphPainter({
    required this.itemCount,
    required this.visualOrder,
    required this.leftCount,
    required this.fromIndex,
    required this.toIndex,
    required this.leadT,
    required this.trailT,
    required this.settleT,
    required this.progress,
    required this.isAnimating,
    required this.hasCenterGap,
    required this.fabGap,
    required this.fabLocalCenter,
    required this.fabCutoutRadius,
  });

  final int itemCount;
  final List<int> visualOrder;
  final int leftCount;
  final int fromIndex;
  final int toIndex;
  final double leadT;
  final double trailT;
  final double settleT;
  final double progress;
  final bool isAnimating;
  final bool hasCenterGap;
  final double fabGap;
  final Offset fabLocalCenter;
  final double fabCutoutRadius;

  static const Color _crestPink = Color(0xFFFF4DA6);

  @override
  void paint(Canvas canvas, Size size) {
    if (itemCount <= 0 || visualOrder.length != itemCount) return;

    final centers = _centers(size);
    if (fromIndex >= centers.length || toIndex >= centers.length) return;

    final slotW = _slotWidth(size);
    final capsuleR = size.height / 2;
    final midX = size.width / 2;
    final bottom = size.height;

    final fromX = centers[fromIndex];
    final toX = centers[toIndex];
    final currentX = lerpDouble(fromX, toX, leadT)!;
    final trailX = lerpDouble(fromX, toX, trailT)!;
    final stretch = (currentX - trailX).abs();

    // Continuous low waterline (reference: liquid runs under inactive tabs).
    final waterY = bottom - size.height * 0.14;
    // Full flood of the active tab — covers icon + label completely.
    final fillTop = size.height * 0.04;
    final bounce = (settleT > 1.0 ? (settleT - 1.0) : 0.0) * 2.0;
    final topY = math.max(1.5, fillTop - bounce);

    // Active pool width ≈ one tab (+ stretch while morphing).
    final poolHalf = slotW * 0.58 + stretch * 0.25;
    var poolL = currentX - poolHalf;
    var poolR = currentX + poolHalf;

    final isLeftEdge = currentX < slotW * 0.85;
    final isRightEdge = currentX > size.width - slotW * 0.85;

    // End tabs flood all the way into the capsule round.
    if (isLeftEdge) poolL = 0;
    if (isRightEdge) poolR = size.width;

    // Keep a soft gap from the FAB well so liquid wraps, not clips hard.
    final fabR = hasCenterGap ? fabCutoutRadius + 2.5 : 0.0;
    if (fabR > 0) {
      final wellL = midX - fabR - 4;
      final wellR = midX + fabR + 4;
      if (currentX < midX && poolR > wellL) {
        // Allow waterline under FAB; only trim the *high* pool later via path.
      } else if (currentX > midX && poolL < wellR) {
        // Same — free surface will S-curve before the well.
      }
    }

    // Slope span: how far the free surface takes to drop from fill → waterline.
    final slopeSpan = slotW * 0.85 + stretch * 0.15;

    final path = Path();

    // ---- Build one continuous liquid body (reservoir + waterline) ----
    if (isRightEdge) {
      // Flood right lobe; waterline runs left across the bar.
      final riseX = math.max(0.0, poolL);
      final flatStart = math.min(size.width, riseX + slopeSpan * 0.15);

      path.moveTo(0, bottom);
      path.lineTo(0, waterY);
      path.lineTo(riseX, waterY);
      // Soft S-curve up into the full-height pool.
      path.cubicTo(
        riseX + slopeSpan * 0.35,
        waterY,
        flatStart - slopeSpan * 0.15,
        topY + (waterY - topY) * 0.12,
        flatStart,
        topY,
      );
      path.lineTo(size.width, topY);
      path.lineTo(size.width, bottom);
      path.close();
    } else if (isLeftEdge) {
      // Flood left lobe; waterline runs right.
      final fallX = math.min(size.width, poolR);
      final flatEnd = math.max(0.0, fallX - slopeSpan * 0.15);

      path.moveTo(0, bottom);
      path.lineTo(0, topY);
      path.lineTo(flatEnd, topY);
      path.cubicTo(
        flatEnd + slopeSpan * 0.15,
        topY + (waterY - topY) * 0.12,
        fallX - slopeSpan * 0.35,
        waterY,
        fallX,
        waterY,
      );
      path.lineTo(size.width, waterY);
      path.lineTo(size.width, bottom);
      path.close();
    } else {
      // Mid tab: waterline both sides, full flood over the active slot.
      final leftRise = poolL;
      final rightFall = poolR;
      final leftFlat = leftRise + slopeSpan * 0.2;
      final rightFlat = rightFall - slopeSpan * 0.2;

      path.moveTo(0, bottom);
      path.lineTo(0, waterY);
      path.lineTo(leftRise, waterY);
      path.cubicTo(
        leftRise + slopeSpan * 0.35,
        waterY,
        leftFlat - slopeSpan * 0.1,
        topY + (waterY - topY) * 0.1,
        leftFlat,
        topY,
      );
      path.lineTo(rightFlat, topY);
      path.cubicTo(
        rightFlat + slopeSpan * 0.1,
        topY + (waterY - topY) * 0.1,
        rightFall - slopeSpan * 0.35,
        waterY,
        rightFall,
        waterY,
      );
      path.lineTo(size.width, waterY);
      path.lineTo(size.width, bottom);
      path.close();
    }

    // Capsule clip + FAB well cutout (meniscus around +).
    final capsule = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(capsuleR),
        ),
      );
    var liquid = Path.combine(PathOperation.intersect, path, capsule);
    if (fabR > 0) {
      final cut = Path()
        ..addOval(Rect.fromCircle(center: fabLocalCenter, radius: fabR));
      liquid = Path.combine(PathOperation.difference, liquid, cut);
    }

    // Drop the flat bottom waterline (and its side "wings") entirely.
    // Morph S-curves above waterY stay; only the active pool bottom is restored.
    final waterlineBand = Path()
      ..addRect(Rect.fromLTRB(0, waterY - 0.5, size.width, bottom + 1));
    liquid = Path.combine(PathOperation.difference, liquid, waterlineBand);
    final poolBottom = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(poolL, waterY - 0.5, poolR, bottom),
          bottomLeft: Radius.circular(capsuleR),
          bottomRight: Radius.circular(capsuleR),
        ),
      );
    liquid = Path.combine(
      PathOperation.union,
      liquid,
      Path.combine(PathOperation.intersect, poolBottom, capsule),
    );
    if (fabR > 0) {
      final cut = Path()
        ..addOval(Rect.fromCircle(center: fabLocalCenter, radius: fabR));
      liquid = Path.combine(PathOperation.difference, liquid, cut);
    }

    final bounds = liquid.getBounds();
    if (bounds.isEmpty) return;

    canvas.drawPath(
      liquid,
      Paint()
        ..isAntiAlias = true
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.brandDark,
            AppColors.brand,
            _crestPink.withValues(alpha: 0.95),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(bounds),
    );

    // Free-surface crest (glass refraction along the liquid top edge).
    final crest = Path();
    if (isRightEdge) {
      final riseX = math.max(0.0, poolL);
      final flatStart = math.min(size.width, riseX + slopeSpan * 0.15);
      crest.moveTo(riseX, waterY);
      crest.cubicTo(
        riseX + slopeSpan * 0.35,
        waterY,
        flatStart - slopeSpan * 0.15,
        topY + (waterY - topY) * 0.12,
        flatStart,
        topY,
      );
      crest.lineTo(size.width - capsuleR * 0.35, topY);
    } else if (isLeftEdge) {
      final fallX = math.min(size.width, poolR);
      final flatEnd = math.max(0.0, fallX - slopeSpan * 0.15);
      crest.moveTo(capsuleR * 0.35, topY);
      crest.lineTo(flatEnd, topY);
      crest.cubicTo(
        flatEnd + slopeSpan * 0.15,
        topY + (waterY - topY) * 0.12,
        fallX - slopeSpan * 0.35,
        waterY,
        fallX,
        waterY,
      );
    } else {
      final leftRise = poolL;
      final rightFall = poolR;
      final leftFlat = leftRise + slopeSpan * 0.2;
      final rightFlat = rightFall - slopeSpan * 0.2;
      crest.moveTo(leftRise, waterY);
      crest.cubicTo(
        leftRise + slopeSpan * 0.35,
        waterY,
        leftFlat - slopeSpan * 0.1,
        topY + (waterY - topY) * 0.1,
        leftFlat,
        topY,
      );
      crest.lineTo(rightFlat, topY);
      crest.cubicTo(
        rightFlat + slopeSpan * 0.1,
        topY + (waterY - topY) * 0.1,
        rightFall - slopeSpan * 0.35,
        waterY,
        rightFall,
        waterY,
      );
    }

    canvas.save();
    canvas.clipPath(liquid);
    canvas.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.55)
        ..isAntiAlias = true,
    );

    // Micro-droplets along the free surface (reference look).
    _paintDroplets(
      canvas,
      size: size,
      currentX: currentX,
      toX: toX,
      fromX: fromX,
      topY: topY,
      waterY: waterY,
      poolL: poolL,
      poolR: poolR,
      isLeftEdge: isLeftEdge,
      isRightEdge: isRightEdge,
    );
    canvas.restore();
  }

  void _paintDroplets(
    Canvas canvas, {
    required Size size,
    required double currentX,
    required double toX,
    required double fromX,
    required double topY,
    required double waterY,
    required double poolL,
    required double poolR,
    required bool isLeftEdge,
    required bool isRightEdge,
  }) {
    // Settled droplets near the slope (always a few, like the mock).
    final dropPaint = Paint()..isAntiAlias = true;
    final midSurfaceY = lerpDouble(topY, waterY, 0.45)!;

    void drop(double x, double y, double r, double a) {
      dropPaint.color = AppColors.brand.withValues(alpha: a);
      canvas.drawCircle(Offset(x, y), r, dropPaint);
    }

    if (isRightEdge) {
      drop(poolL + 10, midSurfaceY - 4, 2.4, 0.55);
      drop(poolL + 22, midSurfaceY + 6, 1.6, 0.4);
      drop(poolL - 6, waterY - 8, 1.3, 0.35);
    } else if (isLeftEdge) {
      drop(poolR - 10, midSurfaceY - 4, 2.4, 0.55);
      drop(poolR - 22, midSurfaceY + 6, 1.6, 0.4);
      drop(poolR + 6, waterY - 8, 1.3, 0.35);
    } else {
      drop(poolL + 8, midSurfaceY - 2, 2.0, 0.45);
      drop(poolR - 8, midSurfaceY - 2, 2.0, 0.45);
      drop(currentX, topY + 10, 1.4, 0.3);
    }

    // Extra splash only while morphing.
    if (isAnimating && progress < 0.82) {
      final fade = (1.0 - (progress / 0.82)).clamp(0.0, 1.0);
      final dir = toX >= fromX ? 1.0 : -1.0;
      final jump = math.sin(progress * math.pi) * 11.0;
      drop(currentX + dir * 18, topY - jump + 8, 2.2 * fade, fade * 0.75);
      drop(currentX + dir * 28, topY - jump * 0.5 + 14, 1.4 * fade, fade * 0.5);
    }
  }

  double _slotWidth(Size size) {
    final usable = math.max(1.0, size.width - (hasCenterGap ? fabGap : 0));
    return usable / itemCount;
  }

  List<double> _centers(Size size) {
    final usable = math.max(1.0, size.width - (hasCenterGap ? fabGap : 0));
    final slotW = usable / itemCount;
    final out = List<double>.filled(itemCount, 0);
    var x = 0.0;
    for (var v = 0; v < visualOrder.length; v++) {
      if (v == leftCount && hasCenterGap) x += fabGap;
      final logical = visualOrder[v];
      if (logical >= 0 && logical < itemCount) {
        out[logical] = x + slotW / 2;
      }
      x += slotW;
    }
    return out;
  }

  @override
  bool shouldRepaint(covariant _LiquidMorphPainter oldDelegate) {
    return oldDelegate.leadT != leadT ||
        oldDelegate.trailT != trailT ||
        oldDelegate.settleT != settleT ||
        oldDelegate.progress != progress ||
        oldDelegate.isAnimating != isAnimating ||
        oldDelegate.fromIndex != fromIndex ||
        oldDelegate.toIndex != toIndex ||
        oldDelegate.itemCount != itemCount ||
        oldDelegate.leftCount != leftCount ||
        oldDelegate.hasCenterGap != hasCenterGap ||
        oldDelegate.fabGap != fabGap ||
        oldDelegate.fabCutoutRadius != fabCutoutRadius ||
        oldDelegate.fabLocalCenter != fabLocalCenter ||
        !_listEquals(oldDelegate.visualOrder, visualOrder);
  }
}

bool _listEquals(List<int> a, List<int> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
