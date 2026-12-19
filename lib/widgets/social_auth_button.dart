import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

class SocialAuthButton extends StatelessWidget {
  const SocialAuthButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: Ink(
            width: 64,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              border: Border.all(color: AppColors.lightBorder),
            ),
            child: Icon(icon, size: 24, color: AppColors.lightTextPrimary),
          ),
        ),
      ),
    );
  }
}
