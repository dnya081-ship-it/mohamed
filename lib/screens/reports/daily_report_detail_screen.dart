import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/primary_button.dart';

class DailyReportDetailScreen extends StatefulWidget {
  const DailyReportDetailScreen({super.key, required this.reportId});

  final String reportId;

  @override
  State<DailyReportDetailScreen> createState() =>
      _DailyReportDetailScreenState();
}

class _DailyReportDetailScreenState extends State<DailyReportDetailScreen> {
  final _comment = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      await context.read<WorkspaceProvider>().reviewReport(
            manager: user,
            reportId: widget.reportId,
            comment: _comment.text.trim().isEmpty ? null : _comment.text,
          );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final report = context.watch<WorkspaceProvider>().reportById(widget.reportId);

    if (report == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.dailyReportsTitle)),
        body: Center(child: Text(l10n.emptyReports)),
      );
    }

    final canReview = user?.role == UserRole.departmentManager &&
        Authorization.canReviewDailyReports(
          user,
          departmentId: report.departmentId,
        ) &&
        report.status == DailyReportStatus.submitted;

    return Scaffold(
      appBar: AppBar(title: Text(report.employeeName)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            DateFormat.yMMMEd().format(report.date),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(report.summary, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 18),
          for (final entry in report.entries) ...[
            Text(entry.taskTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(entry.workDone),
            if (entry.issues != null && entry.issues!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                entry.issues!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 14),
          ],
          if (report.managerComment != null) ...[
            Text(l10n.managerComment, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(report.managerComment!),
          ],
          if (canReview) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _comment,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.managerComment),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: l10n.markReviewed,
              onPressed: _busy ? null : _review,
            ),
          ] else if (report.status == DailyReportStatus.reviewed) ...[
            const SizedBox(height: 12),
            Chip(
              avatar: const Icon(Icons.check, color: Colors.white, size: 16),
              label: Text(l10n.reportReviewed),
              backgroundColor: AppColors.brand,
              labelStyle: const TextStyle(color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }
}
