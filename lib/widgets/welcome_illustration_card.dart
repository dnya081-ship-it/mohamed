import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_assets.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';

/// Welcome carousel slide.
///
/// Drop final artwork at [AppAssets.welcomeIllustration], then set
/// [_useAssetImage] to `true`.
class WelcomeIllustrationCard extends StatelessWidget {
  const WelcomeIllustrationCard({super.key});

  static const _useAssetImage = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : const Color(0xFFF7F7F8),
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          border: Border.all(color: border),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: _useAssetImage
              ? Image.asset(
                  AppAssets.welcomeIllustration,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _PlaceholderArt(
                      title: l10n.streamlineWorkflow,
                      subtitle: l10n.collaborateCaption,
                    );
                  },
                )
              : _PlaceholderArt(
                  title: l10n.streamlineWorkflow,
                  subtitle: l10n.collaborateCaption,
                ),
        ),
      ),
    );
  }
}

class _PlaceholderArt extends StatelessWidget {
  const _PlaceholderArt({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ColoredBox(
      color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF4F4F6),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.groups_2_outlined,
              size: 72,
              color: AppColors.brand.withValues(alpha: 0.85),
            ),
            const SizedBox(height: 12),
            Icon(
              Icons.space_dashboard_outlined,
              size: 48,
              color:
                  (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary)
                      .withValues(alpha: 0.7),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
