import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

class CodexHeroCard extends StatelessWidget {
  const CodexHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      AppColors.brand.withValues(alpha: 0.35),
                      AppColors.darkSurface,
                    ]
                  : const [
                      Color(0xFFFFE4EC),
                      Color(0xFFFFF1F6),
                      Color(0xFFFFF7FB),
                    ],
            ),
            border: Border.all(
              color: AppColors.brand.withValues(alpha: dark ? 0.35 : 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brand.withValues(alpha: dark ? 0.12 : 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: dark ? 0.12 : 0.85),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 34, color: AppColors.brand),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.brand,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
