import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/app_date_formats.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/task_model.dart';
import 'package:usermanager/services/task_service.dart';

enum IncomingTaskSheetResult { accepted, declined, timedOut, dismissed }

/// Presto-style incoming task modal (Stitch design).
class IncomingTaskBottomSheet extends StatefulWidget {
  const IncomingTaskBottomSheet({
    super.key,
    required this.task,
    this.responseSeconds = 45,
    this.onTimeout,
  });

  final TaskModel task;
  final int responseSeconds;
  final VoidCallback? onTimeout;

  static Future<IncomingTaskSheetResult?> show(
    BuildContext context,
    TaskModel task, {
    int responseSeconds = 45,
    VoidCallback? onTimeout,
  }) {
    return showModalBottomSheet<IncomingTaskSheetResult>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) => IncomingTaskBottomSheet(
        task: task,
        responseSeconds: responseSeconds,
        onTimeout: onTimeout,
      ),
    );
  }

  @override
  State<IncomingTaskBottomSheet> createState() =>
      _IncomingTaskBottomSheetState();
}

class _IncomingTaskBottomSheetState extends State<IncomingTaskBottomSheet>
    with SingleTickerProviderStateMixin {
  late int _remaining;
  Timer? _timer;
  var _showDecline = false;
  var _busy = false;
  var _acceptedVisual = false;
  _DeclineReason? _selectedReason = _DeclineReason.capacity;
  final _otherNote = TextEditingController();

  @override
  void initState() {
    super.initState();
    _remaining = widget.responseSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _busy || _acceptedVisual) return;
      if (_remaining <= 1) {
        _timer?.cancel();
        setState(() => _remaining = 0);
        widget.onTimeout?.call();
        Navigator.of(context).pop(IncomingTaskSheetResult.timedOut);
        return;
      }
      setState(() => _remaining -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otherNote.dispose();
    super.dispose();
  }

  Color get _sheetColor =>
      AppColors.isDark(context) ? const Color(0xFF1E1E1E) : Colors.white;

  Future<void> _accept() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _acceptedVisual = true;
    });
    HapticFeedback.mediumImpact();
    try {
      await context.read<TaskService>().acceptTask(widget.task.id);
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      Navigator.of(context).pop(IncomingTaskSheetResult.accepted);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _acceptedVisual = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _confirmDecline() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final reason = switch (_selectedReason) {
      _DeclineReason.capacity => l10n.declineReasonCapacity,
      _DeclineReason.meeting => l10n.declineReasonMeeting,
      _DeclineReason.mismatch => l10n.declineReasonMismatch,
      _DeclineReason.conflict => l10n.declineReasonConflict,
      _DeclineReason.other => _otherNote.text.trim().isEmpty
          ? l10n.declineReasonOther
          : _otherNote.text.trim(),
      null => null,
    };
    if (reason == null || reason.isEmpty) return;

    setState(() => _busy = true);
    try {
      await context.read<TaskService>().declineTask(widget.task.id, reason);
      if (!mounted) return;
      Navigator.of(context).pop(IncomingTaskSheetResult.declined);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  String _priorityLabel(AppLocalizations l10n) {
    return switch (widget.task.priority.toLowerCase()) {
      'high' => l10n.priorityHighBadge,
      'low' => l10n.priorityLowBadge,
      _ => l10n.priorityMediumBadge,
    };
  }

  String _dueLabel(AppLocalizations l10n) {
    final due = widget.task.dueDate;
    final now = DateTime.now();
    final sameDay =
        due.year == now.year && due.month == now.month && due.day == now.day;
    final time = AppDateFormats.timeOnly(context, due);
    if (sameDay) {
      return l10n.dueLabelWithValue(l10n.dueTodayAt(time));
    }
    return l10n.dueLabelWithValue(AppDateFormats.mediumDateTime(context, due));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return String.fromCharCode(parts.first.runes.first).toUpperCase();
    }
    return '${String.fromCharCode(parts.first.runes.first)}'
            '${String.fromCharCode(parts.last.runes.first)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.92,
            maxWidth: 520,
          ),
          child: Material(
            color: _sheetColor,
            elevation: 16,
            shadowColor: Colors.black54,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.borderOf(context),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _showDecline
                          ? _DeclinePane(
                              key: const ValueKey('decline'),
                              selected: _selectedReason,
                              otherController: _otherNote,
                              busy: _busy,
                              onSelect: (r) =>
                                  setState(() => _selectedReason = r),
                              onClose: () =>
                                  setState(() => _showDecline = false),
                              onConfirm: _confirmDecline,
                              onKeep: () =>
                                  setState(() => _showDecline = false),
                            )
                          : _IncomingPane(
                              key: const ValueKey('incoming'),
                              task: widget.task,
                              remaining: _remaining,
                              total: widget.responseSeconds,
                              busy: _busy,
                              acceptedVisual: _acceptedVisual,
                              priorityLabel: _priorityLabel(l10n),
                              dueLabel: _dueLabel(l10n),
                              initials: _initials(widget.task.assignedBy),
                              onAccept: _accept,
                              onDecline: () =>
                                  setState(() => _showDecline = true),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 120,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.textPrimaryOf(context)
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _DeclineReason { capacity, meeting, mismatch, conflict, other }

class _IncomingPane extends StatelessWidget {
  const _IncomingPane({
    super.key,
    required this.task,
    required this.remaining,
    required this.total,
    required this.busy,
    required this.acceptedVisual,
    required this.priorityLabel,
    required this.dueLabel,
    required this.initials,
    required this.onAccept,
    required this.onDecline,
  });

  final TaskModel task;
  final int remaining;
  final int total;
  final bool busy;
  final bool acceptedVisual;
  final String priorityLabel;
  final String dueLabel;
  final String initials;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = task.assignedByTitle ?? '';

    return Column(
      key: const ValueKey('incoming-col'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PulseDot(),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: AppColors.brandDark,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.newTaskIncoming.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.brandDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            _CountdownChip(remaining: remaining, total: total),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    priorityLabel.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('•', style: TextStyle(color: AppColors.textSecondaryOf(context))),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dueLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          task.title,
          style: TextStyle(
            fontSize: 22,
            height: 1.25,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.mutedFill(context),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.brand.withValues(alpha: 0.15),
                backgroundImage: task.senderAvatar != null &&
                        task.senderAvatar!.startsWith('http')
                    ? NetworkImage(task.senderAvatar!)
                    : null,
                onBackgroundImageError: task.senderAvatar != null &&
                        task.senderAvatar!.startsWith('http')
                    ? (_, _) {}
                    : null,
                child: task.senderAvatar != null &&
                        task.senderAvatar!.startsWith('http')
                    ? null
                    : Text(
                        initials,
                        style: const TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.assignedBy,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    Text(
                      l10n.assignedByLabel(
                        role.isEmpty ? task.assignedBy : role,
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (task.verified)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, size: 14, color: AppColors.brand),
                      const SizedBox(width: 4),
                      Text(
                        l10n.verifiedBadge.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.brand,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.mutedFill(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.description,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              if (task.branchTag != null ||
                  task.estimateLabel != null ||
                  task.kpiPoints != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (task.branchTag != null)
                      _MetaChip(
                        icon: Icons.call_split_rounded,
                        label: task.branchTag!,
                      ),
                    if (task.estimateLabel != null)
                      _MetaChip(
                        icon: Icons.schedule_rounded,
                        label: l10n.estimateHoursChip(task.estimateLabel!),
                      ),
                    if (task.kpiPoints != null)
                      _MetaChip(
                        icon: Icons.star_rounded,
                        label: l10n.kpiPointsChip(task.kpiPoints!),
                        accent: true,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SwipeToAccept(
          enabled: !busy,
          accepted: acceptedVisual,
          label: acceptedVisual
              ? l10n.taskAcceptedFeedback
              : l10n.swipeToAcceptTask,
          onAccepted: onAccept,
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: busy ? null : onDecline,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.error,
            minimumSize: const Size.fromHeight(44),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.close_rounded, size: 18),
              const SizedBox(width: 6),
              Text(
                l10n.declineTaskAction,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeclinePane extends StatelessWidget {
  const _DeclinePane({
    super.key,
    required this.selected,
    required this.otherController,
    required this.busy,
    required this.onSelect,
    required this.onClose,
    required this.onConfirm,
    required this.onKeep,
  });

  final _DeclineReason? selected;
  final TextEditingController otherController;
  final bool busy;
  final ValueChanged<_DeclineReason> onSelect;
  final VoidCallback onClose;
  final VoidCallback onConfirm;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cancel_rounded,
                          color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.declineTaskReasonTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.declineTaskReasonSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClose,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.mutedFill(context),
              ),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Divider(color: AppColors.borderOf(context)),
        const SizedBox(height: 8),
        _ReasonTile(
          icon: Icons.battery_charging_full_rounded,
          title: l10n.declineReasonCapacity,
          subtitle: l10n.declineReasonCapacityDesc,
          selected: selected == _DeclineReason.capacity,
          onTap: () => onSelect(_DeclineReason.capacity),
        ),
        const SizedBox(height: 8),
        _ReasonTile(
          icon: Icons.event_busy_rounded,
          title: l10n.declineReasonMeeting,
          subtitle: l10n.declineReasonMeetingDesc,
          selected: selected == _DeclineReason.meeting,
          onTap: () => onSelect(_DeclineReason.meeting),
        ),
        const SizedBox(height: 8),
        _ReasonTile(
          icon: Icons.code_rounded,
          title: l10n.declineReasonMismatch,
          subtitle: l10n.declineReasonMismatchDesc,
          selected: selected == _DeclineReason.mismatch,
          onTap: () => onSelect(_DeclineReason.mismatch),
        ),
        const SizedBox(height: 8),
        _ReasonTile(
          icon: Icons.warning_amber_rounded,
          title: l10n.declineReasonConflict,
          subtitle: l10n.declineReasonConflictDesc,
          selected: selected == _DeclineReason.conflict,
          onTap: () => onSelect(_DeclineReason.conflict),
        ),
        const SizedBox(height: 8),
        _OtherReasonTile(
          selected: selected == _DeclineReason.other,
          controller: otherController,
          onTap: () => onSelect(_DeclineReason.other),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton.icon(
            onPressed: busy ? null : onConfirm,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.remove_circle_outline),
            label: Text(
              l10n.confirmDeclineTask,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: busy ? null : onKeep,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.mutedFill(context),
              foregroundColor: AppColors.textPrimaryOf(context),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              l10n.keepTaskAction,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.brand.withValues(alpha: 0.08)
          : AppColors.mutedFill(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.borderOf(context),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.brand.withValues(alpha: 0.15)
                      : AppColors.card(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: selected
                      ? AppColors.brand
                      : AppColors.textSecondaryOf(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.brand : Colors.transparent,
                  border: Border.all(
                    color: selected
                        ? AppColors.brand
                        : AppColors.borderOf(context),
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtherReasonTile extends StatelessWidget {
  const _OtherReasonTile({
    required this.selected,
    required this.controller,
    required this.onTap,
  });

  final bool selected;
  final TextEditingController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: selected
          ? AppColors.brand.withValues(alpha: 0.08)
          : AppColors.mutedFill(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.borderOf(context),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.brand.withValues(alpha: 0.15)
                          : AppColors.card(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.edit_note_rounded,
                      size: 18,
                      color: selected
                          ? AppColors.brand
                          : AppColors.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.declineReasonOther,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                  ),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? AppColors.brand : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? AppColors.brand
                            : AppColors.borderOf(context),
                        width: 2,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                onTap: onTap,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: l10n.declineReasonOtherHint,
                  filled: true,
                  fillColor: AppColors.card(context),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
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

class _SwipeToAccept extends StatefulWidget {
  const _SwipeToAccept({
    required this.enabled,
    required this.accepted,
    required this.label,
    required this.onAccepted,
  });

  final bool enabled;
  final bool accepted;
  final String label;
  final VoidCallback onAccepted;

  @override
  State<_SwipeToAccept> createState() => _SwipeToAcceptState();
}

class _SwipeToAcceptState extends State<_SwipeToAccept> {
  double _drag = 0;
  var _completing = false;

  @override
  void didUpdateWidget(covariant _SwipeToAccept oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.accepted && !_completing) {
      setState(() => _completing = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    const trackH = 56.0;
    const thumb = 48.0;
    const pad = 4.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = math.max(0.0, constraints.maxWidth - thumb - pad * 2);
        final progress = maxDrag == 0 ? 0.0 : (_drag / maxDrag).clamp(0.0, 1.0);

        return Opacity(
          opacity: widget.enabled || widget.accepted ? 1 : 0.7,
          child: Container(
            height: trackH,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                colors: widget.accepted
                    ? const [AppColors.success, Color(0xFF059669)]
                    : const [AppColors.brand, AppColors.brandDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.accepted ? AppColors.success : AppColors.brand)
                      .withValues(alpha: 0.32),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                Center(
                  child: Opacity(
                    opacity: (1 - progress * 1.4).clamp(0.0, 1.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        if (!widget.accepted) ...[
                          const SizedBox(width: 4),
                          Icon(
                            isRtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            color: Colors.white.withValues(alpha: 0.85),
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: isRtl ? null : pad + _drag,
                  right: isRtl ? pad + _drag : null,
                  top: pad,
                  child: GestureDetector(
                    onHorizontalDragUpdate: widget.enabled && !widget.accepted
                        ? (details) {
                            final delta =
                                isRtl ? -details.delta.dx : details.delta.dx;
                            setState(() {
                              _drag = (_drag + delta).clamp(0.0, maxDrag);
                            });
                          }
                        : null,
                    onHorizontalDragEnd: widget.enabled && !widget.accepted
                        ? (_) {
                            if (_drag >= maxDrag * 0.75) {
                              setState(() {
                                _drag = maxDrag;
                                _completing = true;
                              });
                              widget.onAccepted();
                            } else {
                              setState(() => _drag = 0);
                            }
                          }
                        : null,
                    child: Container(
                      width: thumb,
                      height: thumb,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Transform.scale(
                        scaleX: isRtl && !widget.accepted && !_completing
                            ? -1
                            : 1,
                        child: Icon(
                          widget.accepted || _completing
                              ? Icons.check_rounded
                              : Icons.double_arrow_rounded,
                          color: widget.accepted
                              ? AppColors.success
                              : AppColors.brand,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CountdownChip extends StatelessWidget {
  const _CountdownChip({required this.remaining, required this.total});

  final int remaining;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : remaining / total;
    final mm = (remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (remaining % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.mutedFill(context),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 2.6,
                  backgroundColor: AppColors.borderOf(context),
                  color: AppColors.brand,
                ),
                const Icon(Icons.timer, size: 13, color: AppColors.brand),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$mm:$ss',
            style: const TextStyle(
              color: AppColors.brand,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (1 - t) * 0.7,
                child: Transform.scale(
                  scale: 1 + t,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.brand.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: accent ? AppColors.brand : AppColors.textSecondaryOf(context),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
