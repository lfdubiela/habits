import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/overall/cubit/overall_cubit.dart';
import 'package:habits/features/overall/cubit/overall_state.dart';
import 'package:habits/features/today/cubit/today_cubit.dart';
import 'package:intl/intl.dart';

const _emojiStyle = TextStyle(
  fontFamilyFallback: AppTheme.emojiFontFallback,
);

class OverallScreen extends StatelessWidget {
  const OverallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OverallCubit, OverallState>(
      builder: (context, state) {
        final cubit = context.read<OverallCubit>();
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            leading: GestureDetector(
              onTap: () => unawaited(
                showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: AppColors.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  builder: (_) => _ReorderSheet(
                    habits: state.habits,
                    onReorder:
                        context.read<TodayCubit>().reorderHabits,
                  ),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.only(left: 12),
                child: Icon(Icons.sort, color: AppColors.textPrimary),
              ),
            ),
            title: PopupMenuButton<String?>(
              onSelected: cubit.setHabitFilter,
              color: AppColors.surfaceVariant,
              itemBuilder: (_) => [
                const PopupMenuItem<String?>(
                  child: Text(
                    'All',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ),
                ...state.habits.map(
                  (h) => PopupMenuItem<String?>(
                    value: h.id,
                    child: Text(
                      '${h.emoji}  ${h.name}',
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                  ),
                ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.selectedHabitFilter == null
                        ? 'All'
                        : () {
                            final h = state.habits.firstWhere(
                              (h) => h.id == state.selectedHabitFilter,
                              orElse: () => state.habits.first,
                            );
                            return '${h.emoji}  ${h.name}';
                          }(),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.textPrimary),
                ],
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.add,
                      color: Colors.black, size: 20),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _MonthlyCalendar(state: state, cubit: cubit),
                      const SizedBox(height: 16),
                      _StatsCard(state: state),
                      const SizedBox(height: 16),
                      _DoneTodaySection(state: state),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReorderSheet extends StatefulWidget {
  const _ReorderSheet({required this.habits, required this.onReorder});
  final List<Habit> habits;
  final void Function(int, int) onReorder;

  @override
  State<_ReorderSheet> createState() => _ReorderSheetState();
}

class _ReorderSheetState extends State<_ReorderSheet> {
  late List<Habit> _habits;

  @override
  void initState() {
    super.initState();
    _habits = List<Habit>.from(widget.habits);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.textSecondary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Reorder Habits',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ReorderableListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _habits.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                final insertAt =
                    newIndex > oldIndex ? newIndex - 1 : newIndex;
                final item = _habits.removeAt(oldIndex);
                _habits.insert(insertAt, item);
              });
              widget.onReorder(oldIndex, newIndex);
            },
            itemBuilder: (_, index) {
              final h = _habits[index];
              return ListTile(
                key: ValueKey(h.id),
                leading: Text(h.emoji,
                    style: const TextStyle(
                        fontSize: 22,
                        fontFamilyFallback: AppTheme.emojiFontFallback)),
                title: Text(
                  h.name,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                trailing: const Icon(Icons.drag_handle,
                    color: AppColors.textSecondary),
              );
            },
          ),
        ),
        SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
      ],
    );
  }
}

class _MonthlyCalendar extends StatelessWidget {
  const _MonthlyCalendar({required this.state, required this.cubit});
  final OverallState state;
  final OverallCubit cubit;

  @override
  Widget build(BuildContext context) {
    final month = state.focusMonth;
    final today = DateTime.now();

    // Days in month
    final firstDay = DateTime(month.year, month.month);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);

    // Offset: week starts Monday (1=Mon..7=Sun)
    final startOffset = (firstDay.weekday - 1) % 7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: cubit.previousMonth,
                child: const Icon(Icons.chevron_left,
                    color: AppColors.textPrimary),
              ),
              Text(
                DateFormat('MM/yyyy').format(month),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              GestureDetector(
                onTap: cubit.nextMonth,
                child: const Icon(Icons.chevron_right,
                    color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Weekday labels
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _DayLabel('M'), _DayLabel('T'), _DayLabel('W'),
              _DayLabel('T'), _DayLabel('F'), _DayLabel('S'), _DayLabel('S'),
            ],
          ),
          const SizedBox(height: 8),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: startOffset + daysInMonth,
            itemBuilder: (_, index) {
              if (index < startOffset) return const SizedBox();
              final dayNum = index - startOffset + 1;
              final day = DateTime(month.year, month.month, dayNum);
              final isToday = day.year == today.year &&
                  day.month == today.month &&
                  day.day == today.day;
              final status = state.dayStatus(day);
              return _CalendarDay(
                day: dayNum,
                isToday: isToday,
                status: status,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: AppColors.textSecondary, fontSize: 12),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.isToday,
    required this.status,
  });

  final int day;
  final bool isToday;
  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: isToday
                ? Border.all(color: AppColors.teal, width: 2)
                : Border.all(color: AppColors.surfaceVariant, width: 1),
            color: _bgColor(status),
          ),
          alignment: Alignment.center,
          child: Text(
            '$day',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
          ),
        ),
        if (isToday)
          Positioned(
            top: 0,
            child: Text(
            '👑',
            style: _emojiStyle.copyWith(fontSize: 8),
          ),
          ),
        if (status == DayStatus.perfect && !isToday)
          Positioned(
            bottom: 2,
            child: Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal,
              ),
            ),
          ),
      ],
    );
  }

  Color _bgColor(DayStatus s) => switch (s) {
        DayStatus.perfect => AppColors.teal.withValues(alpha: 0.2),
        DayStatus.partial => Colors.orange.withValues(alpha: 0.15),
        DayStatus.missed => Colors.red.withValues(alpha: 0.1),
        DayStatus.empty => Colors.transparent,
      };
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.state});
  final OverallState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Monthly rate ring
          SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: state.monthlyRate / 100,
                    strokeWidth: 10,
                    backgroundColor: AppColors.surfaceVariant,
                    valueColor: const AlwaysStoppedAnimation(AppColors.teal),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${state.monthlyRate.toInt()}%',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'Monthly Rate',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const Icon(Icons.compare_arrows,
                        color: AppColors.textSecondary, size: 16),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 4 stats in 2x2 grid
          Row(
            children: [
              _StatTile(
                icon: '🎯',
                iconBg: const Color(0xFF8B6914),
                value: '${state.bestStreak}',
                unit: 'Day',
                label: 'Best Streaks',
              ),
              _StatTile(
                icon: '📅',
                iconBg: const Color(0xFF2A3F6F),
                value: '${state.perfectDays}',
                unit: 'Day',
                label: 'Perfect Days',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatTile(
                icon: '✅',
                iconBg: const Color(0xFF1A4A3A),
                value: '${state.habitsDone}',
                unit: '',
                label: 'Habits Done',
              ),
              _StatTile(
                icon: '📊',
                iconBg: const Color(0xFF3A1A5A),
                value: state.dailyAverage.toStringAsFixed(1),
                unit: '',
                label: 'Daily Average',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconBg,
    required this.value,
    required this.unit,
    required this.label,
  });

  final String icon;
  final Color iconBg;
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBg,
            ),
            alignment: Alignment.center,
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: unit,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneTodaySection extends StatelessWidget {
  const _DoneTodaySection({required this.state});
  final OverallState state;

  @override
  Widget build(BuildContext context) {
    final logs = state.doneTodayLogs;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Done Today',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              Row(
                children: const [
                  Text('More',
                      style: TextStyle(color: AppColors.textSecondary)),
                  Icon(Icons.chevron_right,
                      color: AppColors.textSecondary, size: 18),
                ],
              ),
            ],
          ),
          const Divider(color: AppColors.surfaceVariant),
          if (logs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Nothing logged today yet.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...logs.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${entry.time.hour.toString().padLeft(2, '0')}:${entry.time.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(entry.habit.emoji,
                                style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.habit.name,
                                style: const TextStyle(
                                    color: AppColors.textPrimary),
                              ),
                            ),
                            Text(
                              '${entry.value.toInt()}',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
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
