import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/primary_button.dart';

class DailyReportFormScreen extends StatefulWidget {
  const DailyReportFormScreen({super.key});

  @override
  State<DailyReportFormScreen> createState() => _DailyReportFormScreenState();
}

class _DailyReportFormScreenState extends State<DailyReportFormScreen> {
  final _summary = TextEditingController();
  final Map<String, TextEditingController> _work = {};
  final Map<String, TextEditingController> _issues = {};
  var _busy = false;

  @override
  void dispose() {
    _summary.dispose();
    for (final c in _work.values) {
      c.dispose();
    }
    for (final c in _issues.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<WorkTask> _todayTasks(List<WorkTask> all) {
    final active = {
      WorkTaskStatus.accepted,
      WorkTaskStatus.inProgress,
      WorkTaskStatus.blocked,
      WorkTaskStatus.underReview,
      WorkTaskStatus.returned,
      WorkTaskStatus.overdue,
      WorkTaskStatus.completed,
    };
    return all.where((t) => active.contains(t.status)).toList();
  }

  Future<void> _submit(List<WorkTask> tasks) async {
    final l10n = AppLocalizations.of(context);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    if (_summary.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reasonRequired)),
      );
      return;
    }
    final entries = <DailyReportTaskEntry>[];
    for (final task in tasks) {
      final work = _work[task.id]?.text.trim() ?? '';
      if (work.isEmpty) continue;
      entries.add(
        DailyReportTaskEntry(
          taskId: task.id,
          taskTitle: task.title,
          workDone: work,
          issues: _issues[task.id]?.text.trim().isEmpty == true
              ? null
              : _issues[task.id]?.text.trim(),
        ),
      );
    }
    setState(() => _busy = true);
    try {
      await context.read<WorkspaceProvider>().submitDailyReport(
            employee: user,
            summary: _summary.text,
            entries: entries,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final workspace = context.watch<WorkspaceProvider>();
    final tasks = _todayTasks(workspace.tasks);

    for (final task in tasks) {
      _work.putIfAbsent(task.id, TextEditingController.new);
      _issues.putIfAbsent(task.id, TextEditingController.new);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyReportTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _summary,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.dailySummaryLabel),
          ),
          const SizedBox(height: 16),
          for (final task in tasks) ...[
            Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _work[task.id],
              decoration: InputDecoration(labelText: l10n.reportTaskWork),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _issues[task.id],
              decoration: InputDecoration(labelText: l10n.reportTaskIssues),
            ),
            const SizedBox(height: 16),
          ],
          PrimaryButton(
            label: l10n.submitReport,
            onPressed: _busy ? null : () => _submit(tasks),
          ),
        ],
      ),
    );
  }
}
