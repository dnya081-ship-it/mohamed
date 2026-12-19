import 'package:flutter/material.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.role,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final UserRole? role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = NavDestinations.forRole(role, l10n);
    final barColor = AppColors.navBar(context);
    final inactive = AppColors.navInactiveOf(context);

    return Material(
      color: barColor.withValues(alpha: 0.96),
      elevation: 0,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.navBorderOf(context)),
            ),
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onChanged(i),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 22,
                            color: i == index ? AppColors.brand : inactive,
                          ),
                          if (i == index) ...[
                            const SizedBox(height: 3),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.brand,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ] else
                            const SizedBox(height: 8),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: i == index
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: i == index ? AppColors.brand : inactive,
                            ),
                          ),
                        ],
                      ),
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
