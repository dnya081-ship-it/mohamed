import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/work_task.dart';

enum DmQuickStatusFilter { all, neu, inProgress, review, done }

extension DmQuickStatusFilterX on DmQuickStatusFilter {
  Set<WorkTaskStatus> get statuses => switch (this) {
        DmQuickStatusFilter.all => {},
        DmQuickStatusFilter.neu => {WorkTaskStatus.pendingAcceptance},
        DmQuickStatusFilter.inProgress => {
          WorkTaskStatus.accepted,
          WorkTaskStatus.inProgress,
          WorkTaskStatus.returned,
        },
        DmQuickStatusFilter.review => {WorkTaskStatus.underReview},
        DmQuickStatusFilter.done => {WorkTaskStatus.completed},
      };
}

class DmTaskFilterBar extends StatelessWidget {
  const DmTaskFilterBar({
    super.key,
    required this.quick,
    required this.onQuickChanged,
    required this.selectedStatuses,
    required this.selectedAssignees,
    required this.selectedPriorities,
    required this.lateOnly,
    required this.stuckOnly,
    required this.reviewOnly,
    required this.staff,
    required this.onOpenAdvanced,
    required this.onClear,
    required this.onRemoveStatus,
    required this.onRemoveAssignee,
    required this.onRemovePriority,
    required this.onClearLate,
    required this.onClearStuck,
    required this.onClearReview,
  });

  final DmQuickStatusFilter quick;
  final ValueChanged<DmQuickStatusFilter> onQuickChanged;
  final Set<WorkTaskStatus> selectedStatuses;
  final Set<int> selectedAssignees;
  final Set<WorkTaskPriority> selectedPriorities;
  final bool lateOnly;
  final bool stuckOnly;
  final bool reviewOnly;
  final List<StaffPerformance> staff;
  final VoidCallback onOpenAdvanced;
  final VoidCallback onClear;
  final ValueChanged<WorkTaskStatus> onRemoveStatus;
  final ValueChanged<int> onRemoveAssignee;
  final ValueChanged<WorkTaskPriority> onRemovePriority;
  final VoidCallback onClearLate;
  final VoidCallback onClearStuck;
  final VoidCallback onClearReview;

  int get _advancedCount =>
      selectedStatuses.length +
      selectedAssignees.length +
      selectedPriorities.length +
      (lateOnly ? 1 : 0) +
      (stuckOnly ? 1 : 0) +
      (reviewOnly ? 1 : 0);

  bool get _hasAdvanced => _advancedCount > 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(DmQuickStatusFilter, String)>[
      (DmQuickStatusFilter.all, l10n.filterAll),
      (DmQuickStatusFilter.neu, l10n.filterNew),
      (DmQuickStatusFilter.inProgress, l10n.filterInProgress),
      (DmQuickStatusFilter.review, DmCopy.awaitingReview(context)),
      (DmQuickStatusFilter.done, l10n.filterDone),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.mutedFill(context),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: GestureDetector(
                      onTap: () => onQuickChanged(item.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: quick == item.$1
                              ? AppColors.card(context)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: quick == item.$1
                              ? AppColors.cardShadow(context)
                              : null,
                        ),
                        child: Text(
                          item.$2,
                          style: TextStyle(
                            color: quick == item.$1
                                ? AppColors.textPrimaryOf(context)
                                : AppColors.textSecondaryOf(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenAdvanced,
                icon: Badge(
                  isLabelVisible: _hasAdvanced,
                  label: Text('$_advancedCount'),
                  backgroundColor: AppColors.brand,
                  child: Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                label: Text(
                  DmCopy.filters(context),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  side: BorderSide(color: AppColors.borderOf(context)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            if (_hasAdvanced || quick != DmQuickStatusFilter.all) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: onClear,
                child: Text(
                  DmCopy.clearFilters(context),
                  style: const TextStyle(
                    color: AppColors.brand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (_hasAdvanced) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final s in selectedStatuses)
                  _ActiveChip(
                    label: EmployeeCopy.taskStatus(l10n, s),
                    onDeleted: () => onRemoveStatus(s),
                  ),
                for (final p in selectedPriorities)
                  _ActiveChip(
                    label: EmployeeCopy.taskPriority(l10n, p),
                    onDeleted: () => onRemovePriority(p),
                  ),
                for (final id in selectedAssignees)
                  _ActiveChip(
                    label: () {
                      for (final e in staff) {
                        if (e.employee.id == id) {
                          return e.employee.name.split(' ').first;
                        }
                      }
                      return '#$id';
                    }(),
                    onDeleted: () => onRemoveAssignee(id),
                  ),
                if (lateOnly)
                  _ActiveChip(
                    label: DmCopy.overdue(context),
                    onDeleted: onClearLate,
                  ),
                if (stuckOnly)
                  _ActiveChip(
                    label: DmCopy.stuck(context),
                    onDeleted: onClearStuck,
                  ),
                if (reviewOnly)
                  _ActiveChip(
                    label: DmCopy.awaitingReview(context),
                    onDeleted: onClearReview,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onDeleted});

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: InputChip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIconColor: AppColors.brand,
        backgroundColor: AppColors.brand.withValues(alpha: 0.12),
        side: BorderSide.none,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: AppColors.brand,
        ),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

Future<void> showDmTaskFilterSheet({
  required BuildContext context,
  required Set<WorkTaskStatus> selectedStatuses,
  required Set<int> selectedAssignees,
  required Set<WorkTaskPriority> selectedPriorities,
  required bool lateOnly,
  required bool stuckOnly,
  required bool reviewOnly,
  required List<StaffPerformance> staff,
  required void Function({
    required Set<WorkTaskStatus> statuses,
    required Set<int> assignees,
    required Set<WorkTaskPriority> priorities,
    required bool lateOnly,
    required bool stuckOnly,
    required bool reviewOnly,
  }) onApply,
}) async {
  var statuses = {...selectedStatuses};
  var assignees = {...selectedAssignees};
  var priorities = {...selectedPriorities};
  var late = lateOnly;
  var stuck = stuckOnly;
  var review = reviewOnly;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return StatefulBuilder(
        builder: (context, setModal) {
          Widget sectionTitle(String text) => Padding(
                padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                child: Text(
                  text,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              );

          Widget option({
            required String label,
            required bool selected,
            required VoidCallback onTap,
          }) {
            return InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selected
                      ? AppColors.brand.withValues(alpha: 0.12)
                      : AppColors.mutedFill(context),
                  border: Border.all(
                    color: selected
                        ? AppColors.brand
                        : AppColors.borderOf(context),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 20,
                      color: selected
                          ? AppColors.brand
                          : AppColors.textSecondaryOf(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final maxH = MediaQuery.sizeOf(context).height * 0.82;
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 10,
                  bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderOf(context),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DmCopy.filters(context),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModal(() {
                              statuses.clear();
                              assignees.clear();
                              priorities.clear();
                              late = false;
                              stuck = false;
                              review = false;
                            });
                          },
                          child: Text(DmCopy.clearFilters(context)),
                        ),
                      ],
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          sectionTitle(DmCopy.filterStatus(context)),
                          for (final s in const [
                            WorkTaskStatus.pendingAcceptance,
                            WorkTaskStatus.inProgress,
                            WorkTaskStatus.blocked,
                            WorkTaskStatus.underReview,
                            WorkTaskStatus.returned,
                            WorkTaskStatus.completed,
                            WorkTaskStatus.overdue,
                            WorkTaskStatus.rejected,
                          ]) ...[
                            option(
                              label: EmployeeCopy.taskStatus(l10n, s),
                              selected: statuses.contains(s),
                              onTap: () => setModal(() {
                                if (!statuses.add(s)) statuses.remove(s);
                              }),
                            ),
                            const SizedBox(height: 6),
                          ],
                          sectionTitle(DmCopy.filterPriority(context)),
                          for (final p in WorkTaskPriority.values) ...[
                            option(
                              label: EmployeeCopy.taskPriority(l10n, p),
                              selected: priorities.contains(p),
                              onTap: () => setModal(() {
                                if (!priorities.add(p)) {
                                  priorities.remove(p);
                                }
                              }),
                            ),
                            const SizedBox(height: 6),
                          ],
                          sectionTitle(l10n.navEmployees),
                          for (final e in staff) ...[
                            option(
                              label: e.employee.name,
                              selected: assignees.contains(e.employee.id),
                              onTap: () => setModal(() {
                                final id = e.employee.id;
                                if (!assignees.add(id)) {
                                  assignees.remove(id);
                                }
                              }),
                            ),
                            const SizedBox(height: 6),
                          ],
                          sectionTitle(DmCopy.needsAction(context)),
                          option(
                            label: DmCopy.overdue(context),
                            selected: late,
                            onTap: () => setModal(() => late = !late),
                          ),
                          const SizedBox(height: 6),
                          option(
                            label: DmCopy.stuck(context),
                            selected: stuck,
                            onTap: () => setModal(() => stuck = !stuck),
                          ),
                          const SizedBox(height: 6),
                          option(
                            label: DmCopy.awaitingReview(context),
                            selected: review,
                            onTap: () => setModal(() => review = !review),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () {
                        onApply(
                          statuses: statuses,
                          assignees: assignees,
                          priorities: priorities,
                          lateOnly: late,
                          stuckOnly: stuck,
                          reviewOnly: review,
                        );
                        Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(l10n.saveAction),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
