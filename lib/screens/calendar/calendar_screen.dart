import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/calendar_event.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';

enum _CalendarScope { month, week, day }

/// Full-screen CODEX calendar — tasks & appointments by date.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    this.showBack = true,
  });

  /// When false (e.g. embedded in bottom nav), hides the back control.
  final bool showBack;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDay;
  _CalendarScope _scope = _CalendarScope.month;
  var _loadingCalendar = true;

  String? _department;
  String? _employee;
  CalendarItemStatus? _status;
  CalendarEventKind? _kind;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    _visibleMonth = DateTime(now.year, now.month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadCalendar());
    });
  }

  Future<void> _loadCalendar() async {
    final workspace = context.read<WorkspaceProvider>();
    final start = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);
    final end = DateTime(_visibleMonth.year, _visibleMonth.month + 2, 0);
    await workspace.loadCalendar(from: start, to: end);
    if (mounted) setState(() => _loadingCalendar = false);
  }

  List<CalendarEvent> get _all =>
      context.watch<WorkspaceProvider>().calendarEvents;

  /// Team filters (department / employee) are for managers only.
  bool _canUseTeamFilters(UserModel? user) =>
      Authorization.isDepartmentManager(user) ||
      Authorization.isGeneralManager(user);

  List<CalendarEvent> _filteredFor(UserModel? user) {
    final ownOnly = Authorization.isEmployee(user);
    final selfName = user?.name.trim() ?? '';
    final dmOnly = Authorization.isDepartmentManager(user);
    final deptName = user?.departmentName?.trim();

    return _all.where((e) {
      // Employee calendar: only events assigned to the signed-in user.
      if (ownOnly) {
        if (selfName.isEmpty ||
            e.employeeName.trim().toLowerCase() != selfName.toLowerCase()) {
          return false;
        }
      } else if (dmOnly) {
        // Department manager: own department only (privacy).
        if (deptName != null &&
            deptName.isNotEmpty &&
            e.department.trim().toLowerCase() != deptName.toLowerCase()) {
          return false;
        }
        if (_department != null && e.department != _department) return false;
        if (_employee != null && e.employeeName != _employee) return false;
      } else {
        // GM: optional team filters across company.
        if (_department != null && e.department != _department) return false;
        if (_employee != null && e.employeeName != _employee) return false;
      }
      if (_status != null && e.status != _status) return false;
      if (_kind != null && e.kind != _kind) return false;
      return true;
    }).toList();
  }

  List<CalendarEvent> _forDay(DateTime day, List<CalendarEvent> filtered) {
    return filtered.where((e) => e.overlapsDay(day)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  Map<DateTime, List<CalendarEvent>> _byDay(List<CalendarEvent> filtered) {
    final map = <DateTime, List<CalendarEvent>>{};
    for (final e in filtered) {
      final key = e.day;
      map.putIfAbsent(key, () => []).add(e);
    }
    return map;
  }

  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDay = DateTime(now.year, now.month, now.day);
      _visibleMonth = DateTime(now.year, now.month);
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      if (_scope == _CalendarScope.month) {
        final last = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0);
        if (_selectedDay.month != _visibleMonth.month ||
            _selectedDay.year != _visibleMonth.year) {
          _selectedDay = DateTime(
            _visibleMonth.year,
            _visibleMonth.month,
            _selectedDay.day.clamp(1, last.day),
          );
        }
      }
    });
  }

  void _shiftWeek(int delta) {
    setState(() {
      _selectedDay = _selectedDay.add(Duration(days: 7 * delta));
      _visibleMonth = DateTime(_selectedDay.year, _selectedDay.month);
    });
  }

  void _shiftDay(int delta) {
    setState(() {
      _selectedDay = _selectedDay.add(Duration(days: delta));
      _visibleMonth = DateTime(_selectedDay.year, _selectedDay.month);
    });
  }

  void _onAdd() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.calendarAddComingSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final user = context.watch<AuthProvider>().user;
    final showTeamFilters = _canUseTeamFilters(user);
    final filtered = _filteredFor(user);
    final dayItems = _forDay(_selectedDay, filtered);
    final eventsByDay = _byDay(filtered);
    final departments = _all.map((e) => e.department).toSet().toList()..sort();
    final employees = _all.map((e) => e.employeeName).toSet().toList()..sort();

    // Shell tabs already reserve the nav via CodexShellBody; standalone
    // routes only need device safe-area clearance.
    final bottomPad = widget.showBack
        ? 40.0 + MediaQuery.paddingOf(context).bottom
        : 24.0;
    if (_loadingCalendar) {
      return Scaffold(
        body: CodexAmbientBackground(
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final content = CodexAmbientBackground(
      child: SafeArea(
        bottom: widget.showBack,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CalendarHeader(
              title: l10n.calendarTitle,
              subtitle: l10n.calendarSubtitle,
              showBack: widget.showBack,
              onBack: () => Navigator.of(context).maybePop(),
              onToday: _goToday,
              onAdd: _onAdd,
              todayLabel: l10n.calendarToday,
            ),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _MonthControls(
                            label: DateFormat.yMMMM(locale).format(_visibleMonth),
                            onPrev: () {
                              switch (_scope) {
                                case _CalendarScope.month:
                                  _shiftMonth(-1);
                                case _CalendarScope.week:
                                  _shiftWeek(-1);
                                case _CalendarScope.day:
                                  _shiftDay(-1);
                                }
                              },
                              onNext: () {
                                switch (_scope) {
                                  case _CalendarScope.month:
                                    _shiftMonth(1);
                                  case _CalendarScope.week:
                                    _shiftWeek(1);
                                  case _CalendarScope.day:
                                    _shiftDay(1);
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            _ScopeSwitch(
                              scope: _scope,
                              monthLabel: l10n.calendarViewMonth,
                              weekLabel: l10n.calendarViewWeek,
                              dayLabel: l10n.calendarViewDay,
                              onChanged: (v) => setState(() => _scope = v),
                            ),
                            const SizedBox(height: 14),
                            _FilterRow(
                              showTeamFilters: showTeamFilters,
                              departments: departments,
                              employees: employees,
                              department: _department,
                              employee: _employee,
                              status: _status,
                              kind: _kind,
                              onDepartment: (v) =>
                                  setState(() => _department = v),
                              onEmployee: (v) => setState(() => _employee = v),
                              onStatus: (v) => setState(() => _status = v),
                              onKind: (v) => setState(() => _kind = v),
                            ),
                            const SizedBox(height: 16),
                            if (_scope == _CalendarScope.month)
                              _MonthGrid(
                                month: _visibleMonth,
                                selected: _selectedDay,
                                eventsByDay: eventsByDay,
                                onSelect: (d) => setState(() {
                                  _selectedDay = d;
                                  _visibleMonth = DateTime(d.year, d.month);
                                }),
                              )
                            else if (_scope == _CalendarScope.week)
                              _WeekStrip(
                                selected: _selectedDay,
                                eventsByDay: eventsByDay,
                                onSelect: (d) => setState(() {
                                  _selectedDay = d;
                                  _visibleMonth = DateTime(d.year, d.month);
                                }),
                              )
                            else
                              _DayHero(
                                day: _selectedDay,
                                count: dayItems.length,
                              ),
                            const SizedBox(height: 22),
                            Text(
                              l10n.calendarDaySchedule,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat.yMMMEd(locale).format(_selectedDay),
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  if (dayItems.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad),
                        child: _EmptySchedule(message: l10n.calendarEmptyDay),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPad),
                      sliver: SliverList.separated(
                        itemCount: dayItems.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          return _TimelineCard(
                            event: dayItems[i],
                            showConnector: i < dayItems.length - 1,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.showBack) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.canvas(context),
      body: content,
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.title,
    required this.subtitle,
    required this.showBack,
    required this.onBack,
    required this.onToday,
    required this.onAdd,
    required this.todayLabel,
  });

  final String title;
  final String subtitle;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onToday;
  final VoidCallback onAdd;
  final String todayLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        showBack ? 8 : 16,
        8,
        16,
        8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showBack)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              color: AppColors.textPrimaryOf(context),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _HeaderChip(
            label: todayLabel,
            onTap: onToday,
            filled: false,
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.brand,
            shape: const CircleBorder(),
            elevation: 0,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onAdd,
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.add_rounded, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.label,
    required this.onTap,
    required this.filled,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled
          ? AppColors.brand
          : AppColors.brand.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: filled ? Colors.white : AppColors.brand,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Month / scope controls ──────────────────────────────────────────────────

class _MonthControls extends StatelessWidget {
  const _MonthControls({
    required this.label,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
        ),
        _RoundIconButton(icon: Icons.chevron_left_rounded, onTap: onPrev),
        const SizedBox(width: 6),
        _RoundIconButton(icon: Icons.chevron_right_rounded, onTap: onNext),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      shape: CircleBorder(
        side: BorderSide(color: AppColors.borderOf(context)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 22, color: AppColors.textPrimaryOf(context)),
        ),
      ),
    );
  }
}

class _ScopeSwitch extends StatelessWidget {
  const _ScopeSwitch({
    required this.scope,
    required this.monthLabel,
    required this.weekLabel,
    required this.dayLabel,
    required this.onChanged,
  });

  final _CalendarScope scope;
  final String monthLabel;
  final String weekLabel;
  final String dayLabel;
  final ValueChanged<_CalendarScope> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.mutedFill(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          for (final entry in [
            (_CalendarScope.month, monthLabel),
            (_CalendarScope.week, weekLabel),
            (_CalendarScope.day, dayLabel),
          ])
            Expanded(
              child: _ScopeTab(
                label: entry.$2,
                selected: scope == entry.$1,
                onTap: () => onChanged(entry.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScopeTab extends StatelessWidget {
  const _ScopeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.card(context) : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? AppColors.brand
                  : AppColors.textSecondaryOf(context),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Filters ─────────────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.showTeamFilters,
    required this.departments,
    required this.employees,
    required this.department,
    required this.employee,
    required this.status,
    required this.kind,
    required this.onDepartment,
    required this.onEmployee,
    required this.onStatus,
    required this.onKind,
  });

  /// Department / employee filters — managers only.
  final bool showTeamFilters;
  final List<String> departments;
  final List<String> employees;
  final String? department;
  final String? employee;
  final CalendarItemStatus? status;
  final CalendarEventKind? kind;
  final ValueChanged<String?> onDepartment;
  final ValueChanged<String?> onEmployee;
  final ValueChanged<CalendarItemStatus?> onStatus;
  final ValueChanged<CalendarEventKind?> onKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (showTeamFilters) ...[
            _FilterChipDropdown<String>(
              label: l10n.calendarFilterDepartment,
              value: department,
              items: departments,
              itemLabel: (v) => v,
              onChanged: onDepartment,
            ),
            const SizedBox(width: 8),
            _FilterChipDropdown<String>(
              label: l10n.calendarFilterEmployee,
              value: employee,
              items: employees,
              itemLabel: (v) => v,
              onChanged: onEmployee,
            ),
            const SizedBox(width: 8),
          ],
          _FilterChipDropdown<CalendarItemStatus>(
            label: l10n.calendarFilterStatus,
            value: status,
            items: CalendarItemStatus.values,
            itemLabel: (v) => _statusLabel(l10n, v),
            onChanged: onStatus,
          ),
          const SizedBox(width: 8),
          _FilterChipDropdown<CalendarEventKind>(
            label: l10n.calendarFilterType,
            value: kind,
            items: CalendarEventKind.values,
            itemLabel: (v) => _kindLabel(l10n, v),
            onChanged: onKind,
          ),
        ],
      ),
    );
  }
}

class _FilterChipDropdown<T> extends StatelessWidget {
  const _FilterChipDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = value != null;
    return PopupMenuButton<T?>(
      onSelected: onChanged,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (context) => [
        PopupMenuItem<T?>(
          value: null,
          child: Text(l10n.filterAll),
        ),
        for (final item in items)
          PopupMenuItem<T?>(
            value: item,
            child: Text(itemLabel(item)),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.brand.withValues(alpha: 0.1)
              : AppColors.card(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.brand : AppColors.borderOf(context),
          ),
          boxShadow: active ? null : AppColors.cardShadow(context),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              active ? itemLabel(value as T) : label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active
                    ? AppColors.brand
                    : AppColors.textSecondaryOf(context),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: active
                  ? AppColors.brand
                  : AppColors.textSecondaryOf(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Month grid ──────────────────────────────────────────────────────────────

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.eventsByDay,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final Map<DateTime, List<CalendarEvent>> eventsByDay;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    final firstWeekday = l10n.firstDayOfWeekIndex; // 0 = Sunday
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstOfMonth = DateTime(month.year, month.month, 1);
    // Dart weekday: Mon=1 … Sun=7. Convert to offset from locale first day.
    final leading = (firstOfMonth.weekday % 7 - firstWeekday + 7) % 7;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);

    final weekdayLabels = _weekdayLabels(context, firstWeekday);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: AppColors.cardShadow(context),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final label in weekdayLabels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 2,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final dayNum = index - leading + 1;
              if (dayNum < 1 || dayNum > daysInMonth) {
                return const SizedBox.shrink();
              }
              final day = DateTime(month.year, month.month, dayNum);
              final key = DateTime(day.year, day.month, day.day);
              final events = eventsByDay[key] ?? const <CalendarEvent>[];
              final isToday = key == todayKey;
              final isSelected = key ==
                  DateTime(selected.year, selected.month, selected.day);

              return _DayCell(
                day: dayNum,
                isToday: isToday,
                isSelected: isSelected,
                events: events,
                onTap: () => onSelect(day),
              );
            },
          ),
        ],
      ),
    );
  }

  List<String> _weekdayLabels(BuildContext context, int firstWeekday) {
    final locale = Localizations.localeOf(context).toString();
    // Reference week starting Sunday.
    final sunday = DateTime(2024, 1, 7);
    return List.generate(7, (i) {
      final d = sunday.add(Duration(days: (firstWeekday + i) % 7));
      return DateFormat.E(locale).format(d);
    });
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.events,
    required this.onTap,
  });

  final int day;
  final bool isToday;
  final bool isSelected;
  final List<CalendarEvent> events;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = events
        .map((e) => e.status.color(context))
        .toSet()
        .take(3)
        .toList();

    Color bg = Colors.transparent;
    Color fg = AppColors.textPrimaryOf(context);
    if (isSelected) {
      bg = AppColors.brand;
      fg = Colors.white;
    } else if (isToday) {
      bg = AppColors.brand.withValues(alpha: 0.12);
      fg = AppColors.brand;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: isToday && !isSelected
              ? Border.all(color: AppColors.brand.withValues(alpha: 0.45))
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected || isToday
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: fg,
              ),
            ),
            const SizedBox(height: 3),
            if (events.isEmpty)
              const SizedBox(height: 6)
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < colors.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : colors[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                  if (events.length > 3) ...[
                    const SizedBox(width: 2),
                    Text(
                      '+${events.length - 3}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? Colors.white70
                            : AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ] else if (events.length >= 2 && colors.length == 1) ...[
                    const SizedBox(width: 2),
                    Text(
                      '${events.length}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? Colors.white70
                            : AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ── Week / day views ────────────────────────────────────────────────────────

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selected,
    required this.eventsByDay,
    required this.onSelect,
  });

  final DateTime selected;
  final Map<DateTime, List<CalendarEvent>> eventsByDay;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    final firstWeekday = l10n.firstDayOfWeekIndex;
    final selectedWd = selected.weekday % 7;
    final startOffset = (selectedWd - firstWeekday + 7) % 7;
    final weekStart = selected.subtract(Duration(days: startOffset));
    final locale = Localizations.localeOf(context).toString();
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: AppColors.cardShadow(context),
      ),
      child: Row(
        children: List.generate(7, (i) {
          final day = weekStart.add(Duration(days: i));
          final key = DateTime(day.year, day.month, day.day);
          final events = eventsByDay[key] ?? const <CalendarEvent>[];
          final isSelected = key ==
              DateTime(selected.year, selected.month, selected.day);
          final isToday = key == todayKey;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                onTap: () => onSelect(day),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brand
                        : isToday
                            ? AppColors.brand.withValues(alpha: 0.1)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat.E(locale).format(day),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white70
                              : AppColors.textSecondaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : isToday
                                  ? AppColors.brand
                                  : AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final e in events.take(3))
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : e.status.color(context),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DayHero extends StatelessWidget {
  const _DayHero({required this.day, required this.count});

  final DateTime day;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandDark, AppColors.brand],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat.EEEE(locale).format(day),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat.yMMMMd(locale).format(day),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              l10n.calendarItemsCount(count),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Schedule cards ──────────────────────────────────────────────────────────

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.event,
    required this.showConnector,
  });

  final CalendarEvent event;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final timeFmt = DateFormat.jm(locale);
    final statusColor = event.status.color(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.35),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
                if (showConnector)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.borderOf(context),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderOf(context)),
                boxShadow: AppColors.cardShadow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                      ),
                      _StatusBadge(
                        label: _statusLabel(l10n, event.status),
                        color: statusColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: AppColors.textSecondaryOf(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${timeFmt.format(event.start)} – ${timeFmt.format(event.end)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MetaChip(
                        icon: Icons.person_outline_rounded,
                        label: event.employeeName,
                      ),
                      _MetaChip(
                        icon: Icons.apartment_rounded,
                        label: event.department,
                      ),
                      _MetaChip(
                        icon: event.kind == CalendarEventKind.task
                            ? Icons.task_alt_rounded
                            : Icons.event_rounded,
                        label: _kindLabel(l10n, event.kind),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.mutedFill(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondaryOf(context)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  const _EmptySchedule({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 36,
            color: AppColors.brand.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

String _statusLabel(AppLocalizations l10n, CalendarItemStatus status) {
  switch (status) {
    case CalendarItemStatus.neu:
      return l10n.taskStatusNew;
    case CalendarItemStatus.accepted:
      return l10n.taskStatusAccepted;
    case CalendarItemStatus.inProgress:
      return l10n.taskStatusInProgress;
    case CalendarItemStatus.completed:
      return l10n.taskStatusCompleted;
    case CalendarItemStatus.delayed:
      return l10n.taskStatusOverdue;
    case CalendarItemStatus.blocked:
      return l10n.taskStatusBlocked;
    case CalendarItemStatus.meeting:
      return l10n.calendarStatusMeeting;
  }
}

String _kindLabel(AppLocalizations l10n, CalendarEventKind kind) {
  switch (kind) {
    case CalendarEventKind.task:
      return l10n.calendarTypeTask;
    case CalendarEventKind.meeting:
      return l10n.calendarTypeMeeting;
    case CalendarEventKind.appointment:
      return l10n.calendarTypeAppointment;
  }
}
