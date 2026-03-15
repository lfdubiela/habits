import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/data/habit_repository.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/new_habit/ui/custom_habit_form_screen.dart';
import 'package:habits/features/today/cubit/today_cubit.dart';
import 'package:habits/features/today/cubit/today_state.dart';

class HabitDetailSheet extends StatefulWidget {
  const HabitDetailSheet({
    required this.habit,
    required this.selectedDay,
    super.key,
  });

  final Habit habit;
  final DateTime selectedDay;

  @override
  State<HabitDetailSheet> createState() => _HabitDetailSheetState();
}

class _HabitDetailSheetState extends State<HabitDetailSheet> {
  final _valueController = TextEditingController(text: '1');

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  int _computeStreak(Habit habit) {
    final today = DateTime.now();
    var streak = 0;
    var day = DateTime(today.year, today.month, today.day);
    while (true) {
      if (!habit.isScheduledFor(day)) break;
      if (!habit.isCompletedForDay(day)) break;
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<HabitLog> _todayLogs(Habit habit) {
    final s = widget.selectedDay;
    return habit.logs.where((l) {
      final d = l.loggedAt;
      return d.year == s.year && d.month == s.month && d.day == s.day;
    }).toList();
  }

  Future<void> _confirmArchive(BuildContext context, TodayCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Archive habit?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'The habit will be hidden going forward but history is kept.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Archive',
              style: TextStyle(color: Colors.orangeAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      cubit.archiveHabit(widget.habit.id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmRemoveFollowing(
    BuildContext context,
    TodayCubit cubit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Remove from following days?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'The habit will be ended as of yesterday and disappear from today forward.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      cubit.removeHabitFromFollowingDays(widget.habit.id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmClearToday(
    BuildContext context,
    TodayCubit cubit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Clear all entries for today?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Clear',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      cubit.deleteLogsForDay(widget.habit.id, widget.selectedDay);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        final habit = state.habits.firstWhere(
          (h) => h.id == widget.habit.id,
          orElse: () => widget.habit,
        );
        final cubit = context.read<TodayCubit>();
        final repo = context.read<HabitRepository>();
        final dayLogs = _todayLogs(habit);
        final streak = _computeStreak(habit);
        final progress = habit.progressForDay(widget.selectedDay);
        final isCompleted = habit.isCompletedForDay(widget.selectedDay);

        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${habit.emoji}  ${habit.name}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamilyFallback: AppTheme.emojiFontFallback,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
                        color: AppColors.textSecondary,
                      ),
                      color: AppColors.surfaceVariant,
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            unawaited(
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BlocProvider.value(
                                    value: cubit,
                                    child: CustomHabitFormScreen(
                                      repo: repo,
                                      editingHabit: habit,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          case 'archive':
                            unawaited(_confirmArchive(context, cubit));
                          case 'remove_following':
                            unawaited(_confirmRemoveFollowing(context, cubit));
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Text(
                            'Edit',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'archive',
                          child: Text(
                            'Archive',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'remove_following',
                          child: Text(
                            'Remove (following days)',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stats row
                Row(
                  children: [
                    _StatCard(
                      label: 'Streak',
                      value: '🔥 $streak days',
                    ),
                    const SizedBox(width: 8),
                    _StatCard(
                      label: 'Today',
                      value:
                          '${progress.toInt()} / ${habit.goalValue.toInt()} ${habit.goalUnitLabel}',
                    ),
                    const SizedBox(width: 8),
                    _StatCard(
                      label: 'Status',
                      value: isCompleted ? '✅ Done' : '⭕ Pending',
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Today's logs
                const Text(
                  "Today's Logs",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (dayLogs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No entries yet',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  ...dayLogs.map(
                    (log) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${log.loggedAt.hour.toString().padLeft(2, '0')}:${log.loggedAt.minute.toString().padLeft(2, '0')}  —  ${log.value.toInt()} ${habit.goalUnitLabel}',
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => cubit.deleteLog(habit.id, log.id),
                      ),
                    ),
                  ),

                // Clear today button
                if (dayLogs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        foregroundColor: Colors.redAccent,
                      ),
                      onPressed: () =>
                          unawaited(_confirmClearToday(context, cubit)),
                      child: const Text("Clear today's entries"),
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // Add entry section
                const Text(
                  'Add entry',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _valueController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                          hintText: '1',
                          hintStyle: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                          suffixText: habit.goalUnitLabel,
                          suffixStyle: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final value =
                            double.tryParse(_valueController.text) ?? 1;
                        cubit.logValue(habit.id, value);
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Add',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamilyFallback: AppTheme.emojiFontFallback,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
