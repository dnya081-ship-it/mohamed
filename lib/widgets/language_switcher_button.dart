import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/settings_provider.dart';

class LanguageSwitcherButton extends StatelessWidget {
  const LanguageSwitcherButton({
    super.key,
    this.onBrand = false,
  });

  /// White translucent chip for brand-colored headers (login).
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final border = onBrand
        ? Colors.white.withValues(alpha: 0.3)
        : (Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBorder
            : AppColors.lightBorder);
    final foreground = onBrand
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;

    return Tooltip(
      message: l10n.toggleLanguageTooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: settings.toggleLocale,
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: onBrand
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.white,
              borderRadius: const BorderRadius.all(Radius.circular(999)),
              border: Border.all(color: border),
              boxShadow: onBrand
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.translate_rounded,
                  size: 14,
                  color: onBrand ? Colors.white : AppColors.brand,
                ),
                const SizedBox(width: 6),
                Text(
                  settings.languageLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: onBrand
                        ? Colors.white
                        : foreground.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
