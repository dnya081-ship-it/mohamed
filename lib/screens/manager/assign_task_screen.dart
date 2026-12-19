import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/primary_button.dart';

class AssignTaskScreen extends StatefulWidget {
  const AssignTaskScreen({super.key});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  UserModel? _assignee;
  DateTime _due = DateTime.now().add(const Duration(days: 2));
  WorkTaskPriority _priority = WorkTaskPriority.medium;
  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _due = picked);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final user = context.read<AuthProvider>().user;
    if (user == null || user.departmentId == null || _assignee == null) return;
    if (_title.text.trim().isEmpty || _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reasonRequired)),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<WorkspaceProvider>().assignTask(
            creator: user,
            title: _title.text,
            description: _description.text,
            assigneeId: _assignee!.id,
            assigneeName: _assignee!.name,
            departmentId: user.departmentId!,
            dueDate: _due,
            priority: _priority,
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
    final user = context.watch<AuthProvider>().user;
    final workspace = context.watch<WorkspaceProvider>();
    final employees = user?.departmentId == null
        ? const <UserModel>[]
        : workspace.employeesForDepartment(user!.departmentId!);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.assignTaskTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.taskTitleLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            maxLines: 4,
            decoration: InputDecoration(labelText: l10n.taskDescriptionLabel),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<UserModel>(
            initialValue: _assignee,
            decoration: InputDecoration(labelText: l10n.selectEmployee),
            items: [
              for (final emp in employees)
                DropdownMenuItem(value: emp, child: Text(emp.name)),
            ],
            onChanged: (value) => setState(() => _assignee = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<WorkTaskPriority>(
            initialValue: _priority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: [
              for (final p in WorkTaskPriority.values)
                DropdownMenuItem(value: p, child: Text(p.name)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _priority = value);
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.dueDateLabel),
            subtitle: Text(DateFormat.yMMMd().format(_due)),
            trailing: const Icon(Icons.calendar_month_outlined),
            onTap: _pickDue,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.submitAction,
            onPressed: _busy ? null : _submit,
            isLoading: _busy,
          ),
        ],
      ),
    );
  }
}
