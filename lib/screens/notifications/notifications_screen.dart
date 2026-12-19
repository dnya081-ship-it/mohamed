import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final workspace = context.watch<WorkspaceProvider>();
    final items = workspace.notifications;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (user != null && workspace.unreadNotifications > 0)
            TextButton(
              onPressed: () {
                context.read<WorkspaceProvider>().markAllNotificationsRead(user);
              },
              child: Text(l10n.saveAction),
            ),
        ],
      ),
      body: CodexAmbientBackground(
        child: items.isEmpty
          ? Center(child: Text(l10n.emptyNotifications))
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const CodexListDivider(),
              itemBuilder: (context, index) {
                final n = items[index];
                return ListTile(
                  leading: Icon(
                    n.read
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                    color: n.read ? null : Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.read ? FontWeight.w500 : FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    '${n.body}\n${DateFormat.MMMd().add_jm().format(n.createdAt)}',
                  ),
                  isThreeLine: true,
                  onTap: () {
                    context.read<WorkspaceProvider>().markNotificationRead(n.id);
                  },
                );
              },
            ),
      ),
    );
  }
}
