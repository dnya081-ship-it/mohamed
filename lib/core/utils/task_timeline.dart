import 'package:flutter/material.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/work_task.dart';

/// Visual stage for the horizontal task timeline (design: 5 nodes).
enum TimelineStageKind {
  accepted,
  inProgress,
  blocked,
  resumed,
  complete,
}

class TaskTimelineStage {
  const TaskTimelineStage({
    required this.kind,
    required this.title,
    required this.icon,
    required this.isDone,
    required this.isActive,
    required this.isFuture,
    this.at,
    this.note,
    this.actorName,
  });

  final TimelineStageKind kind;
  final String title;
  final IconData icon;
  final bool isDone;
  final bool isActive;
  final bool isFuture;
  final DateTime? at;
  final String? note;
  final String? actorName;
}

class TaskTimelineBuilder {
  const TaskTimelineBuilder._();

  static int progressPercent(WorkTask task) {
    return switch (task.status) {
      WorkTaskStatus.pendingAcceptance => 5,
      WorkTaskStatus.accepted => 25,
      WorkTaskStatus.inProgress || WorkTaskStatus.returned => 55,
      WorkTaskStatus.blocked || WorkTaskStatus.overdue => 45,
      WorkTaskStatus.underReview => 85,
      WorkTaskStatus.completed => 100,
      WorkTaskStatus.rejected => 0,
    };
  }

  static List<TaskTimelineStage> build(
    WorkTask task,
    AppLocalizations l10n, {
    String? actorFallback,
  }) {
    final acceptedAt = _firstAt(task, WorkTaskStatus.accepted);
    final firstProgressAt = _firstAt(task, WorkTaskStatus.inProgress);
    final blockedAt = _lastAt(task, WorkTaskStatus.blocked);
    final resumedAt = _resumeAt(task);
    final completeAt = _firstAt(task, WorkTaskStatus.completed) ??
        _firstAt(task, WorkTaskStatus.underReview);

    final hasAccepted = acceptedAt != null ||
        _reached(task.status, after: WorkTaskStatus.accepted);
    final hasProgress = firstProgressAt != null ||
        task.status == WorkTaskStatus.inProgress ||
        task.status == WorkTaskStatus.blocked ||
        task.status == WorkTaskStatus.returned ||
        task.status == WorkTaskStatus.underReview ||
        task.status == WorkTaskStatus.completed ||
        task.status == WorkTaskStatus.overdue;
    final hasBlocked = blockedAt != null ||
        task.status == WorkTaskStatus.blocked ||
        task.blockReason != null;
    final hasResumed = resumedAt != null ||
        (hasBlocked &&
            (task.status == WorkTaskStatus.inProgress ||
                task.status == WorkTaskStatus.underReview ||
                task.status == WorkTaskStatus.completed ||
                task.status == WorkTaskStatus.returned));
    final hasComplete = task.status == WorkTaskStatus.completed ||
        task.status == WorkTaskStatus.underReview;

    final activeKind = switch (task.status) {
      WorkTaskStatus.pendingAcceptance => TimelineStageKind.accepted,
      WorkTaskStatus.accepted => TimelineStageKind.accepted,
      WorkTaskStatus.blocked || WorkTaskStatus.overdue =>
        TimelineStageKind.blocked,
      WorkTaskStatus.inProgress || WorkTaskStatus.returned =>
        hasBlocked ? TimelineStageKind.resumed : TimelineStageKind.inProgress,
      WorkTaskStatus.underReview || WorkTaskStatus.completed =>
        TimelineStageKind.complete,
      WorkTaskStatus.rejected => TimelineStageKind.accepted,
    };

    String noteFor(WorkTaskStatus to) {
      for (final e in task.history.reversed) {
        if (e.to == to && e.note != null && e.note!.trim().isNotEmpty) {
          return e.note!;
        }
      }
      if (to == WorkTaskStatus.blocked && task.blockReason != null) {
        return task.blockReason!;
      }
      if (to == WorkTaskStatus.rejected && task.rejectReason != null) {
        return task.rejectReason!;
      }
      if (to == WorkTaskStatus.completed && task.completionNote != null) {
        return task.completionNote!;
      }
      return task.description;
    }

    final actor = actorFallback ?? task.assigneeName;

    return [
      TaskTimelineStage(
        kind: TimelineStageKind.accepted,
        title: l10n.taskStatusAccepted,
        icon: Icons.check_rounded,
        isDone: hasAccepted && activeKind != TimelineStageKind.accepted,
        isActive: activeKind == TimelineStageKind.accepted,
        isFuture: !hasAccepted && task.status == WorkTaskStatus.pendingAcceptance,
        at: acceptedAt ?? (hasAccepted ? task.createdAt : null),
        note: noteFor(WorkTaskStatus.accepted),
        actorName: task.createdByName,
      ),
      TaskTimelineStage(
        kind: TimelineStageKind.inProgress,
        title: l10n.taskStatusInProgress,
        icon: Icons.trending_up_rounded,
        isDone: hasProgress &&
            activeKind != TimelineStageKind.inProgress &&
            (hasBlocked ||
                activeKind == TimelineStageKind.resumed ||
                activeKind == TimelineStageKind.complete ||
                activeKind == TimelineStageKind.blocked),
        isActive: activeKind == TimelineStageKind.inProgress,
        isFuture: !hasProgress,
        at: firstProgressAt,
        note: noteFor(WorkTaskStatus.inProgress),
        actorName: actor,
      ),
      TaskTimelineStage(
        kind: TimelineStageKind.blocked,
        title: l10n.stageStumble,
        icon: Icons.warning_amber_rounded,
        isDone: hasBlocked && activeKind != TimelineStageKind.blocked,
        isActive: activeKind == TimelineStageKind.blocked,
        isFuture: !hasBlocked,
        at: blockedAt,
        note: noteFor(WorkTaskStatus.blocked),
        actorName: actor,
      ),
      TaskTimelineStage(
        kind: TimelineStageKind.resumed,
        title: l10n.stageResume,
        icon: Icons.play_arrow_rounded,
        isDone: hasResumed && activeKind != TimelineStageKind.resumed,
        isActive: activeKind == TimelineStageKind.resumed,
        isFuture: !hasResumed,
        at: resumedAt ??
            (hasResumed && task.updatedAt != null ? task.updatedAt : null),
        note: noteFor(WorkTaskStatus.inProgress),
        actorName: actor,
      ),
      TaskTimelineStage(
        kind: TimelineStageKind.complete,
        title: l10n.taskStatusCompleted,
        icon: Icons.flag_rounded,
        isDone: task.status == WorkTaskStatus.completed,
        isActive: activeKind == TimelineStageKind.complete,
        isFuture: !hasComplete,
        at: completeAt,
        note: task.completionNote ?? noteFor(WorkTaskStatus.completed),
        actorName: actor,
      ),
    ];
  }

  static DateTime? _firstAt(WorkTask task, WorkTaskStatus to) {
    for (final e in task.history) {
      if (e.to == to) return e.at;
    }
    return null;
  }

  static DateTime? _lastAt(WorkTask task, WorkTaskStatus to) {
    for (final e in task.history.reversed) {
      if (e.to == to) return e.at;
    }
    return null;
  }

  static DateTime? _resumeAt(WorkTask task) {
    var sawBlocked = false;
    for (final e in task.history) {
      if (e.to == WorkTaskStatus.blocked) sawBlocked = true;
      if (sawBlocked && e.to == WorkTaskStatus.inProgress) return e.at;
    }
    return null;
  }

  static bool _reached(WorkTaskStatus status, {required WorkTaskStatus after}) {
    const order = [
      WorkTaskStatus.pendingAcceptance,
      WorkTaskStatus.accepted,
      WorkTaskStatus.inProgress,
      WorkTaskStatus.blocked,
      WorkTaskStatus.underReview,
      WorkTaskStatus.completed,
    ];
    final a = order.indexOf(after);
    final b = order.indexOf(status);
    if (a < 0) return false;
    if (b < 0) {
      return status == WorkTaskStatus.returned ||
          status == WorkTaskStatus.overdue;
    }
    return b >= a;
  }
}
