import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/settings_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/user_avatar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final sectionStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondaryOf(context),
    );

    final bottomPad = showAppBar
        ? 24.0 + MediaQuery.paddingOf(context).bottom
        : 24.0;

    final body = ListView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPad),
      children: [
        if (auth.user != null) ...[
          Text(l10n.myProfileAction, style: sectionStyle),
          const SizedBox(height: 10),
          _ProfileCard(user: auth.user!),
          const SizedBox(height: 28),
        ],
        Text(l10n.settingsAppearance, style: sectionStyle),
        const SizedBox(height: 10),
        _SegmentedChoice<bool>(
          value: settings.isDark,
          onChanged: (isDark) {
            context.read<SettingsProvider>().setDarkMode(isDark);
          },
          items: [
            _SegmentItem(
              value: false,
              label: l10n.themeLight,
              icon: Icons.wb_sunny_rounded,
            ),
            _SegmentItem(
              value: true,
              label: l10n.themeDark,
              icon: Icons.dark_mode_rounded,
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(l10n.settingsLanguage, style: sectionStyle),
        const SizedBox(height: 10),
        _SegmentedChoice<String>(
          value: settings.locale.languageCode,
          onChanged: (code) {
            context.read<SettingsProvider>().setLocale(Locale(code));
          },
          items: [
            _SegmentItem(
              value: 'ar',
              label: l10n.languageArabic,
              icon: Icons.check_rounded,
              showIconOnlyWhenSelected: true,
            ),
            _SegmentItem(
              value: 'en',
              label: l10n.languageEnglishLabel,
            ),
          ],
        ),
        if (auth.user != null) ...[
          const SizedBox(height: 28),
          Text(l10n.accountSectionTitle, style: sectionStyle),
          const SizedBox(height: 10),
          const _LogoutCard(),
        ],
      ],
    );

    if (!showAppBar) {
      return CodexAmbientBackground(child: body);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: CodexAmbientBackground(child: body),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: AppColors.cardShadow(context),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                UserAvatar(user: user, radius: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.email.isNotEmpty
                            ? user.email
                            : l10n.myProfileSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondaryOf(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentItem<T> {
  const _SegmentItem({
    required this.value,
    required this.label,
    this.icon,
    this.showIconOnlyWhenSelected = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool showIconOnlyWhenSelected;
}

class _SegmentedChoice<T> extends StatelessWidget {
  const _SegmentedChoice({
    required this.value,
    required this.onChanged,
    required this.items,
  });

  final T value;
  final ValueChanged<T> onChanged;
  final List<_SegmentItem<T>> items;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkMutedFill : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: _SegmentChip(
                selected: item.value == value,
                label: item.label,
                icon: item.icon,
                showIconOnlyWhenSelected: item.showIconOnlyWhenSelected,
                onTap: () => onChanged(item.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.selected,
    required this.label,
    required this.onTap,
    this.icon,
    this.showIconOnlyWhenSelected = false,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool showIconOnlyWhenSelected;

  @override
  Widget build(BuildContext context) {
    final showIcon =
        icon != null && (!showIconOnlyWhenSelected || selected);

    return Material(
      color: selected ? AppColors.brand : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      elevation: selected ? 1 : 0,
      shadowColor: AppColors.brand.withValues(alpha: 0.35),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showIcon) ...[
                Icon(
                  icon,
                  size: 18,
                  color: selected
                      ? Colors.white
                      : AppColors.textPrimaryOf(context),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: selected
                        ? Colors.white
                        : AppColors.textPrimaryOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutCard extends StatefulWidget {
  const _LogoutCard();

  @override
  State<_LogoutCard> createState() => _LogoutCardState();
}

class _LogoutCardState extends State<_LogoutCard> {
  var _busy = false;

  Future<void> _askConfirmAndSignOut() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            l10n.logoutCardTitle,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          content: Text(
            l10n.logoutDialogPrompt,
            style: TextStyle(
              color: AppColors.textSecondaryOf(context),
              height: 1.35,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE11D48),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(l10n.signOut),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      // Clear session only — [AuthGate] + [SessionNavigator] open Login once.
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      await SessionNavigator.goToLogin(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = AppColors.isDark(context);
    final rose = const Color(0xFFE11D48);

    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _busy ? null : () => unawaited(_askConfirmAndSignOut()),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? rose.withValues(alpha: 0.28)
                  : const Color(0xFFFFE4E6),
            ),
            boxShadow: AppColors.cardShadow(context),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark
                        ? rose.withValues(alpha: 0.18)
                        : const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _busy
                      ? Padding(
                          padding: const EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: rose,
                          ),
                        )
                      : Icon(Icons.logout_rounded, color: rose, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.logoutCardTitle,
                        style: TextStyle(
                          color: rose,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.logoutCardSubtitle,
                        style: TextStyle(
                          color: rose.withValues(alpha: 0.7),
                          fontSize: 13,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark
                        ? rose.withValues(alpha: 0.16)
                        : const Color(0xFFFFF1F2),
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: rose.withValues(alpha: 0.85),
                    size: 18,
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
