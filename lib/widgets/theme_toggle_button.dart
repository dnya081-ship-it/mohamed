import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/settings_provider.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final border = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.lightBorder;
    final foreground = Theme.of(context).colorScheme.onSurface;

    return Tooltip(
      message: l10n.toggleThemeTooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: settings.toggleTheme,
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: border),
            ),
            child: Icon(
              settings.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 18,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}
