import 'package:flutter/material.dart';

/// Scrollable column capped at [maxWidth], used by form and detail screens.
class CenteredContent extends StatelessWidget {
  const CenteredContent({super.key, this.maxWidth = 420, required this.child});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gutter = 24.0;
          final available = constraints.maxWidth - (gutter * 2);
          final width = available > maxWidth ? maxWidth : available;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: 32,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: width < 0 ? 0 : width, child: child),
            ),
          );
        },
      ),
    );
  }
}
