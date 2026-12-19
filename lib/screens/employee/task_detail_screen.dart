import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/app_date_formats.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/core/utils/task_timeline.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/settings_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';

/// Stitch CODEX Task Flow — task details (web-safe ListView layout).
class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _noteController = TextEditingController();
  var _busy = false;
  var _selectedStage = 0;
  var _userPickedStage = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<String?> _promptReason(String label) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(labelText: label),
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
    final text = controller.text.trim();
    if (text.isEmpty) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).reasonRequired)),
      );
      return null;
    }
    return text;
  }

  Future<void> _transition(
    WorkTaskStatus to, {
    bool needReason = false,
    bool needCompletion = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    String? reason;
    String? completion;
    if (needReason) {
      reason = await _promptReason(
        to == WorkTaskStatus.blocked
            ? l10n.blockReasonLabel
            : l10n.rejectReasonLabel,
      );
      if (reason == null) return;
    }
    if (needCompletion) {
      completion = await _promptReason(l10n.completionNoteLabel);
      if (completion == null) return;
    }

    setState(() => _busy = true);
    try {
      if (!mounted) return;
      await context.read<WorkspaceProvider>().transitionTask(
            actor: user,
            taskId: widget.taskId,
            to: to,
            reason: reason,
            completionNote: completion,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveNote() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      await context.read<WorkspaceProvider>().addTaskNote(
            user: user,
            taskId: widget.taskId,
            note: text,
          );
      _noteController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveNote)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _primaryAction(WorkTask task) async {
    final allowed = TaskTransitions.allowedFrom(task.status);
    if (allowed.contains(WorkTaskStatus.accepted)) {
      await _transition(WorkTaskStatus.accepted);
    } else if (allowed.contains(WorkTaskStatus.inProgress) &&
        task.status != WorkTaskStatus.inProgress) {
      await _transition(WorkTaskStatus.inProgress);
    } else if (allowed.contains(WorkTaskStatus.underReview)) {
      await _transition(WorkTaskStatus.underReview);
    } else if (allowed.contains(WorkTaskStatus.completed) &&
        task.status != WorkTaskStatus.underReview) {
      await _transition(WorkTaskStatus.completed, needCompletion: true);
    } else if (task.status == WorkTaskStatus.underReview) {
      await _transition(WorkTaskStatus.completed);
    }
  }

  Future<void> _secondaryAction(WorkTask task) async {
    final allowed = TaskTransitions.allowedFrom(task.status);
    if (allowed.contains(WorkTaskStatus.rejected)) {
      await _transition(WorkTaskStatus.rejected, needReason: true);
    } else if (allowed.contains(WorkTaskStatus.blocked)) {
      await _transition(WorkTaskStatus.blocked, needReason: true);
    } else if (allowed.contains(WorkTaskStatus.returned)) {
      await _transition(WorkTaskStatus.returned, needReason: true);
    }
  }

  String _primaryLabel(AppLocalizations l10n, WorkTask task) {
    final allowed = TaskTransitions.allowedFrom(task.status);
    if (allowed.contains(WorkTaskStatus.accepted)) {
      return l10n.acceptAndContinue;
    }
    if (allowed.contains(WorkTaskStatus.inProgress) &&
        task.status != WorkTaskStatus.inProgress) {
      return l10n.stageResume;
    }
    if (allowed.contains(WorkTaskStatus.underReview)) {
      return l10n.sendForReview;
    }
    if (allowed.contains(WorkTaskStatus.completed)) {
      return task.status == WorkTaskStatus.underReview
          ? l10n.approveTask
          : l10n.completeTask;
    }
    return l10n.acceptAndContinue;
  }

  String _secondaryLabel(AppLocalizations l10n, WorkTask task) {
    final allowed = TaskTransitions.allowedFrom(task.status);
    if (allowed.contains(WorkTaskStatus.rejected)) return l10n.stumbleOrReject;
    if (allowed.contains(WorkTaskStatus.blocked)) return l10n.blockTask;
    if (allowed.contains(WorkTaskStatus.returned)) return l10n.returnTask;
    return l10n.stumbleOrReject;
  }

  bool _canPrimary(WorkTask task, {required bool isAssignee, required bool isManager}) {
    if (isManager && task.status == WorkTaskStatus.underReview) return true;
    if (!isAssignee) return false;
    final allowed = TaskTransitions.allowedFrom(task.status);
    return allowed.contains(WorkTaskStatus.accepted) ||
        allowed.contains(WorkTaskStatus.inProgress) ||
        allowed.contains(WorkTaskStatus.underReview) ||
        (allowed.contains(WorkTaskStatus.completed) &&
            task.status != WorkTaskStatus.underReview);
  }

  bool _canSecondary(WorkTask task, {required bool isAssignee, required bool isManager}) {
    if (isManager && task.status == WorkTaskStatus.underReview) return true;
    if (!isAssignee) return false;
    final allowed = TaskTransitions.allowedFrom(task.status);
    return allowed.contains(WorkTaskStatus.rejected) ||
        allowed.contains(WorkTaskStatus.blocked);
  }

  String _remainingLabel(AppLocalizations l10n, WorkTask task) {
    final diff = task.dueDate.difference(DateTime.now());
    if (diff.isNegative) return l10n.timeRemainingOverdue;
    if (diff.inHours < 1) return l10n.timeRemainingSoon;
    return l10n.hoursRemaining(diff.inHours.clamp(1, 999));
  }

  String _initial(String value) {
    final t = value.trim();
    if (t.isEmpty) return '?';
    return String.fromCharCode(t.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final workspace = context.watch<WorkspaceProvider>();
    final user = auth.user;
    final task = workspace.taskById(widget.taskId);

    if (user == null ||
        task == null ||
        !Authorization.canViewTask(user, task)) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.taskDetailsTitle)),
        body: Center(child: Text(l10n.taskUnavailable)),
      );
    }

    final isAssignee = Authorization.canTransitionTaskAsEmployee(
      user: user,
      assigneeId: task.assigneeId,
    );
    final isManager = Authorization.canReviewTask(
      user,
      departmentId: task.departmentId,
    );
    final stages = TaskTimelineBuilder.build(
      task,
      l10n,
      actorFallback: task.assigneeName,
    );
    final activeIndex = stages.indexWhere((s) => s.isActive);
    final selected = _userPickedStage
        ? _selectedStage.clamp(0, stages.length - 1).toInt()
        : (activeIndex >= 0 ? activeIndex : 0);
    final stage = stages[selected];
    final percent = TaskTimelineBuilder.progressPercent(task);
    final showPrimary =
        _canPrimary(task, isAssignee: isAssignee, isManager: isManager);
    final showSecondary =
        _canSecondary(task, isAssignee: isAssignee, isManager: isManager);

    return Scaffold(
      backgroundColor: AppColors.canvas(context),
      appBar: AppBar(
        backgroundColor: AppColors.canvas(context),
        foregroundColor: AppColors.textPrimaryOf(context),
        elevation: 0,
        titleSpacing: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.codexTaskFlow,
              style: const TextStyle(
                color: AppColors.brand,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              l10n.taskDetailsTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
        actions: [
          if (isAssignee || isManager)
            IconButton(
              tooltip: DmCopy.shareReadonly(context),
              onPressed: () async {
                final link =
                    'https://codex.app/share/task/${task.id}?mode=readonly';
                await Clipboard.setData(ClipboardData(text: link));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${DmCopy.shareCopied(context)}\n${DmCopy.shareBackendNote(context)}',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.share_rounded),
            ),
          if (isAssignee &&
              Authorization.canRequestAssistance(user) &&
              !Authorization.isGeneralManager(user))
            IconButton(
              tooltip: l10n.gridAssistance,
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.assistanceRequest);
              },
              icon: const Icon(Icons.handshake_outlined),
            ),
          IconButton(
            tooltip: settings.isArabic ? 'English' : 'العربية',
            onPressed: settings.toggleLocale,
            icon: const Icon(Icons.translate_rounded),
          ),
          IconButton(
            onPressed: settings.toggleTheme,
            icon: Icon(
              settings.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.brand.withValues(alpha: 0.15),
              child: Text(
                _initial(user.name),
                style: const TextStyle(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Live status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 8, color: AppColors.brand),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.liveFollowing,
                    style: const TextStyle(
                      color: AppColors.brand,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(
                  Icons.schedule,
                  size: 14,
                  color: AppColors.textSecondaryOf(context),
                ),
                const SizedBox(width: 4),
                Text(
                  _remainingLabel(l10n, task),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Timeline hero
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  AppColors.brand,
                  AppColors.brandDark,
                  Color(0xFF780034),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timeline, color: Colors.white70, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.taskTimelineTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.progressDonePercent(percent),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (percent / 100).clamp(0.05, 1.0).toDouble(),
                    minHeight: 3,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var i = 0; i < stages.length; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _userPickedStage = true;
                            _selectedStage = i;
                          }),
                          child: _StageDot(
                            stage: stages[i],
                            selected: i == selected,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(stage.icon, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              stage.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            stage.isActive
                                ? l10n.currentStageBadge
                                : (stage.isDone
                                    ? l10n.stageCompletedBadge
                                    : l10n.stageSoon),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            stage.at != null
                                ? AppDateFormats.timeOnly(context, stage.at!)
                                : l10n.stageSoon,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        stage.note ?? task.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.byActorName(
                                stage.actorName ?? task.assigneeName,
                              ),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.circle,
                            size: 6,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            stage.isActive
                                ? l10n.updatedNow
                                : l10n.loggedInHistory,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${task.createdByName} · ${EmployeeCopy.taskStatus(l10n, task.status)}'
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textSecondaryOf(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.priorityBadge(
                          EmployeeCopy.taskPriority(l10n, task.priority),
                        ),
                        style: const TextStyle(
                          color: AppColors.brand,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  task.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniMeta(
                        icon: Icons.person_outline,
                        label: l10n.assigneeLabel,
                        value: task.assigneeName,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniMeta(
                        icon: Icons.event,
                        label: l10n.dueDateLabel,
                        value: AppDateFormats.mediumDateTime(
                          context,
                          task.dueDate,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (task.blockReason != null) ...[
            const SizedBox(height: 10),
            _Banner(
              color: AppColors.warning,
              text: '${l10n.blockReasonLabel}: ${task.blockReason}',
            ),
          ],
          if (task.rejectReason != null) ...[
            const SizedBox(height: 10),
            _Banner(
              color: AppColors.error,
              text: '${l10n.rejectReasonLabel}: ${task.rejectReason}',
            ),
          ],
          if (task.completionNote != null) ...[
            const SizedBox(height: 10),
            _Banner(
              color: AppColors.success,
              text: '${l10n.completionNoteLabel}: ${task.completionNote}',
            ),
          ],

          const SizedBox(height: 14),

          // Quick note
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_note, color: AppColors.brand),
                    const SizedBox(width: 6),
                    Text(
                      l10n.quickNoteLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _noteController,
                      builder: (context, value, _) => Text(
                        '${value.text.length.clamp(0, 140)}/140',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  maxLength: 140,
                  enabled: !_busy,
                  decoration: InputDecoration(
                    hintText: l10n.quickNoteHint,
                    filled: true,
                    fillColor: AppColors.mutedFill(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    counterText: '',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton(
                    onPressed: _busy ? null : _saveNote,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brand,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.sendNoteAction,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (task.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final note in task.notes.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Text(note),
                ),
              ),
          ],

          if (showPrimary || showSecondary) ...[
            const SizedBox(height: 16),
            if (showPrimary)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _primaryAction(task),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.task_alt),
                  label: Text(
                    _primaryLabel(l10n, task),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            if (showPrimary && showSecondary) const SizedBox(height: 8),
            if (showSecondary)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _secondaryAction(task),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error.withValues(alpha: 0.12),
                    foregroundColor: AppColors.error,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.report_problem_outlined),
                  label: Text(
                    _secondaryLabel(l10n, task),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ],
          ],
        ),
      ),
    );
  }
}

class _StageDot extends StatelessWidget {
  const _StageDot({required this.stage, required this.selected});

  final TaskTimelineStage stage;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final warning =
        stage.kind == TimelineStageKind.blocked && !stage.isFuture;
    final bg = stage.isFuture
        ? Colors.white24
        : (warning ? AppColors.warning : Colors.white);
    final fg = stage.isFuture
        ? Colors.white
        : (warning ? const Color(0xFF0B1C30) : AppColors.brand);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: selected ? 30 : 26,
          height: selected ? 30 : 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : Colors.transparent,
              width: 2,
            ),
          ),
          child: Icon(stage.icon, size: 14, color: fg),
        ),
        const SizedBox(height: 4),
        Text(
          stage.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: warning ? const Color(0xFFFDE68A) : Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          stage.at != null
              ? AppDateFormats.timeOnly(context, stage.at!)
              : AppLocalizations.of(context).stageSoon,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white70, fontSize: 8),
        ),
      ],
    );
  }
}

class _MiniMeta extends StatelessWidget {
  const _MiniMeta({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.mutedFill(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.brand),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12.5)),
    );
  }
}
