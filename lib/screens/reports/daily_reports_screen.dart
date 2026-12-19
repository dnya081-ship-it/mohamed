import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';

class DailyReportsScreen extends StatelessWidget {
  const DailyReportsScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final reports = context.watch<WorkspaceProvider>().reports;
    final readOnly = user?.role == UserRole.generalManager;

    final body = CodexAmbientBackground(
      child: reports.isEmpty
          ? Center(child: Text(l10n.emptyReports))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final report = reports[index];
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: Theme.of(context)
                          .dividerColor
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  title: Text(report.employeeName),
                  subtitle: Text(
                    '${DateFormat.yMMMd().format(report.date)} · ${report.status == DailyReportStatus.reviewed ? l10n.reportReviewed : l10n.taskStatusPending}',
                  ),
                  trailing: readOnly
                      ? null
                      : Icon(
                          report.status == DailyReportStatus.reviewed
                              ? Icons.check_circle
                              : Icons.chevron_right,
                          color: AppColors.brand,
                        ),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.dailyReportDetail,
                      arguments: report.id,
                    );
                  },
                );
              },
            ),
    );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyReportsTitle)),
      body: body,
    );
  }
}
