import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

class PageDotIndicator extends StatelessWidget {
  const PageDotIndicator({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final inactive = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkIndicatorInactive
        : AppColors.lightIndicatorInactive;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: active ? 22 : 8,
          decoration: BoxDecoration(
            color: active ? AppColors.brand : inactive,
            borderRadius: const BorderRadius.all(Radius.circular(999)),
          ),
        );
      }),
    );
  }
}
