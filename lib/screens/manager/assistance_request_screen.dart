import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/gm_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/assistance_request.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/primary_button.dart';

/// DM assistance hub: outgoing + incoming tabs, plus create form.
class AssistanceRequestScreen extends StatefulWidget {
  const AssistanceRequestScreen({super.key});

  @override
  State<AssistanceRequestScreen> createState() =>
      _AssistanceRequestScreenState();
}

class _AssistanceRequestScreenState extends State<AssistanceRequestScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  final _details = TextEditingController();
  int? _toDepartmentId;
  var _busy = false;

  @override
  void dispose() {
    _tabs.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final user = context.read<AuthProvider>().user;
    if (user == null || _toDepartmentId == null) return;
    if (_details.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reasonRequired)),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<WorkspaceProvider>().requestAssistance(
            fromUser: user,
            toDepartmentId: _toDepartmentId!,
            details: _details.text,
          );
      if (!mounted) return;
      _details.clear();
      setState(() => _toDepartmentId = null);
      _tabs.animateTo(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.saveAction)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decide(
    AssistanceRequest request, {
    required AssistanceRequestStatus status,
    UserModel? helper,
    String? note,
    bool incoming = false,
  }) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<WorkspaceProvider>().decideAssistance(
          actor: user,
          requestId: request.id,
          status: status,
          note: note,
          helperUserId: helper?.id,
          helperUserName: helper?.name,
          incoming: incoming,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final workspace = context.watch<WorkspaceProvider>();
    final deptId = user?.departmentId;
    if (Authorization.isGeneralManager(user)) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.assistanceTitle)),
        body: Center(child: Text(GmCopy.readOnlyBadge(context))),
      );
    }

    final canManage = Authorization.isDepartmentManager(user);
    final isEmployee = Authorization.isEmployee(user);
    // Privacy: employees never see department-wide outgoing/incoming tables.
    final outgoing = (!canManage || deptId == null)
        ? const <AssistanceRequest>[]
        : workspace.outgoingAssistance(departmentId: deptId);
    final incoming = (!canManage || deptId == null)
        ? const <AssistanceRequest>[]
        : workspace.incomingAssistance(departmentId: deptId);
    final myRequests = isEmployee
        ? workspace.assistanceRequests
        : const <AssistanceRequest>[];
    final staff = deptId == null
        ? const <UserModel>[]
        : workspace.employeesForDepartment(deptId);
    final depts = workspace.departments
        .where((d) => d.id != user?.departmentId)
        .toList();

    if (isEmployee) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.assistanceTitle)),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.gridAssistance,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _toDepartmentId,
              decoration: InputDecoration(labelText: l10n.targetDepartment),
              items: [
                for (final d in depts)
                  DropdownMenuItem(value: d.id, child: Text(d.name)),
              ],
              onChanged: (value) => setState(() => _toDepartmentId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _details,
              maxLines: 5,
              decoration: InputDecoration(labelText: l10n.assistanceDetails),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: l10n.saveAction,
              onPressed: _busy ? null : _send,
            ),
            const SizedBox(height: 28),
            Text(
              DmCopy.outgoingRequests(context),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (myRequests.isEmpty)
              Text(
                l10n.emptyTasks,
                style: TextStyle(color: AppColors.textSecondaryOf(context)),
              )
            else
              for (final r in myRequests) ...[
                _EmployeeRequestCard(
                  request: r,
                  onHelperRespond: (accept, reason) async {
                    final u = context.read<AuthProvider>().user;
                    if (u == null) return;
                    await context.read<WorkspaceProvider>().respondAsAssistanceHelper(
                          helper: u,
                          requestId: r.id,
                          accept: accept,
                          reason: reason,
                        );
                  },
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assistanceTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: DmCopy.outgoingRequests(context)),
            Tab(text: DmCopy.incomingRequests(context)),
            Tab(text: l10n.gridAssistance),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _RequestList(
            items: outgoing,
            emptyLabel: DmCopy.outgoingRequests(context),
            canManage: canManage,
            staff: staff,
            onDecide: _decide,
          ),
          _RequestList(
            items: incoming,
            emptyLabel: DmCopy.incomingRequests(context),
            canManage: canManage,
            staff: staff,
            onDecide: _decide,
            incoming: true,
          ),
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<int>(
                initialValue: _toDepartmentId,
                decoration: InputDecoration(labelText: l10n.targetDepartment),
                items: [
                  for (final d in depts)
                    DropdownMenuItem(value: d.id, child: Text(d.name)),
                ],
                onChanged: (value) => setState(() => _toDepartmentId = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _details,
                maxLines: 5,
                decoration: InputDecoration(labelText: l10n.assistanceDetails),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: l10n.saveAction,
                onPressed: _busy ? null : _send,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmployeeRequestCard extends StatelessWidget {
  const _EmployeeRequestCard({
    required this.request,
    required this.onHelperRespond,
  });

  final AssistanceRequest request;
  final Future<void> Function(bool accept, String? reason) onHelperRespond;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isHelperPending =
        request.status == AssistanceRequestStatus.pendingHelper &&
            Authorization.canRespondAsAssistanceHelper(
              context.watch<AuthProvider>().user,
              helperUserId: request.helperUserId,
            );

    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.taskTitle ?? request.details,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '${request.fromDepartmentName ?? ''} → ${request.toDepartmentName ?? ''}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryOf(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(request.status.name),
            if (isHelperPending) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  FilledButton(
                    onPressed: () => onHelperRespond(true, null),
                    child: Text(DmCopy.approve(context)),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () async {
                      final c = TextEditingController();
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(DmCopy.reject(context)),
                          content: TextField(
                            controller: c,
                            decoration: InputDecoration(
                              labelText: l10n.rejectReasonLabel,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(l10n.cancelAction),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(l10n.saveAction),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && c.text.trim().isNotEmpty) {
                        await onHelperRespond(false, c.text.trim());
                      }
                    },
                    child: Text(DmCopy.reject(context)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.items,
    required this.emptyLabel,
    required this.canManage,
    required this.staff,
    required this.onDecide,
    this.incoming = false,
  });

  final List<AssistanceRequest> items;
  final String emptyLabel;
  final bool canManage;
  final List<UserModel> staff;
  final Future<void> Function(
    AssistanceRequest request, {
    required AssistanceRequestStatus status,
    UserModel? helper,
    String? note,
    bool incoming,
  }) onDecide;
  final bool incoming;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          emptyLabel,
          style: TextStyle(color: AppColors.textSecondaryOf(context)),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = items[index];
        return Material(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.taskTitle ?? r.details,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${r.fromDepartmentName ?? r.fromDepartmentId}'
                  ' → ${r.toDepartmentName ?? r.toDepartmentId}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(r.details),
                const SizedBox(height: 6),
                Text(
                  '${r.fromUserName} · ${r.status.name}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brand,
                  ),
                ),
                if (r.managerNote != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    r.managerNote!,
                    style: TextStyle(color: AppColors.warning, fontSize: 12),
                  ),
                ],
                if (canManage && _canDecide(r)) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton(
                        onPressed: () async {
                          if (incoming) {
                            final helper = await showModalBottomSheet<UserModel>(
                              context: context,
                              builder: (context) => SafeArea(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        DmCopy.assignHelper(context),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    for (final e in staff)
                                      ListTile(
                                        title: Text(e.name),
                                        subtitle: Text(e.jobTitle ?? ''),
                                        onTap: () => Navigator.pop(context, e),
                                      ),
                                  ],
                                ),
                              ),
                            );
                            if (helper == null) return;
                            await onDecide(
                              r,
                              status: AssistanceRequestStatus.pendingHelper,
                              helper: helper,
                              note: 'Assigned helper ${helper.name}',
                              incoming: true,
                            );
                          } else {
                            await onDecide(
                              r,
                              status: AssistanceRequestStatus.approved,
                              note: 'Outgoing request approved',
                              incoming: false,
                            );
                          }
                        },
                        child: Text(DmCopy.approve(context)),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          final note = await _promptReason(context);
                          if (note == null) return;
                          await onDecide(
                            r,
                            status: AssistanceRequestStatus.rejected,
                            note: note,
                            incoming: incoming,
                          );
                        },
                        child: Text(DmCopy.reject(context)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  bool _canDecide(AssistanceRequest r) {
    if (incoming) {
      return r.status == AssistanceRequestStatus.pendingReceivingManager ||
          r.status == AssistanceRequestStatus.approved ||
          r.status == AssistanceRequestStatus.helperRejected;
    }
    return r.status == AssistanceRequestStatus.pendingManager ||
        r.status == AssistanceRequestStatus.helperRejected;
  }

  Future<String?> _promptReason(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(DmCopy.decideAssistance(context)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.rejectReasonLabel),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    return controller.text.trim().isEmpty ? null : controller.text.trim();
  }
}
