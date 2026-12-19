import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

/// Light hairline used between list/action rows across CODEX.
class CodexListDivider extends StatelessWidget {
  const CodexListDivider({
    super.key,
    this.indent = 56,
    this.endIndent = 12,
  });

  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.8,
      indent: indent,
      endIndent: endIndent,
      color: AppColors.borderOf(context).withValues(
        alpha: AppColors.isDark(context) ? 0.9 : 0.85,
      ),
    );
  }
}

/// Inserts [CodexListDivider] between widgets (not after the last).
List<Widget> codexDividedChildren(
  List<Widget> children, {
  double indent = 56,
  double endIndent = 12,
}) {
  if (children.isEmpty) return const [];
  final out = <Widget>[];
  for (var i = 0; i < children.length; i++) {
    out.add(children[i]);
    if (i < children.length - 1) {
      out.add(CodexListDivider(indent: indent, endIndent: endIndent));
    }
  }
  return out;
}
