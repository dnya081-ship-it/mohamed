import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';

/// Speed-dial style quick actions for department managers only.
class DmQuickActionsFab extends StatefulWidget {
  const DmQuickActionsFab({super.key});

  @override
  State<DmQuickActionsFab> createState() => _DmQuickActionsFabState();
}

class _DmQuickActionsFabState extends State<DmQuickActionsFab>
    with SingleTickerProviderStateMixin {
  var _open = false;

  void _toggle() => setState(() => _open = !_open);

  Future<void> _go(String route) async {
    setState(() => _open = false);
    await Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Mirror FAB sheet: drawer owns review / reports.
    final actions = [
      (Icons.assignment_ind_outlined, l10n.actionAssignTask, AppRoutes.assignTask),
      (
        Icons.campaign_outlined,
        l10n.actionCreateAnnouncement,
        AppRoutes.createAnnouncement,
      ),
      (
        Icons.handshake_outlined,
        l10n.actionRequestAssistance,
        AppRoutes.assistanceRequest,
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_open) ...[
          for (final action in actions.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MiniAction(
                icon: action.$1,
                label: action.$2,
                onTap: () => _go(action.$3),
              ),
            ),
        ],
        FloatingActionButton(
          heroTag: 'dm-fab',
          onPressed: _toggle,
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0,
            duration: const Duration(milliseconds: 200),
            child: Icon(_open ? Icons.close_rounded : Icons.bolt_rounded),
          ),
        ),
      ],
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.brand),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
