import 'package:equatable/equatable.dart';
import 'package:habits/core/models/habit.dart';

class OverallState extends Equatable {
  const OverallState({
    required this.habits,
    required this.focusMonth,
    this.selectedHabitFilter,
  });

  final List<Habit> habits;

  /// The month currently shown in the calendar.
  final DateTime focusMonth;

  /// null = all habits; otherwise filter by habit id
  final String? selectedHabitFilter;

  List<Habit> get filteredHabits {
    if (selectedHabitFilter == null) return habits;
    return habits.where((h) => h.id == selectedHabitFilter).toList();
  }

  /// Rolling 30-day window ending today.
  DateTime get windowStart =>
      DateTime.now().subtract(const Duration(days: 29));
  DateTime get windowEnd => DateTime.now();

  List<DateTime> get windowDays {
    final days = <DateTime>[];
    var d = windowStart;
    while (!d.isAfter(windowEnd)) {
      days.add(d);
      d = d.add(const Duration(days: 1));
    }
    return days;
  }

  double get monthlyRate {
    final days = windowDays;
    if (days.isEmpty) return 0;
    final mustHabits =
        filteredHabits.where((h) => h.type == HabitType.build).toList();
    if (mustHabits.isEmpty) return 0;

    var completedCount = 0;
    var totalCount = 0;
    for (final day in days) {
      for (final habit in mustHabits) {
        if (!habit.isScheduledFor(day)) continue;
        totalCount++;
        if (habit.isCompletedForDay(day)) completedCount++;
      }
    }
    if (totalCount == 0) return 0;
    return (completedCount / totalCount) * 100;
  }

  int get bestStreak {
    var best = 0;
    var current = 0;
    for (final day in windowDays) {
      final isPerfect = _isPerfectDay(day);
      if (isPerfect) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }

  int get perfectDays =>
      windowDays.where(_isPerfectDay).length;

  int get habitsDone {
    var count = 0;
    for (final day in windowDays) {
      for (final habit in filteredHabits) {
        if (habit.isScheduledFor(day) && habit.isCompletedForDay(day)) {
          count++;
        }
      }
    }
    return count;
  }

  double get dailyAverage {
    if (windowDays.isEmpty) return 0;
    return habitsDone / windowDays.length;
  }

  bool _isPerfectDay(DateTime day) {
    final mustHabits = filteredHabits
        .where((h) => h.type == HabitType.build && h.isScheduledFor(day));
    if (mustHabits.isEmpty) return false;
    return mustHabits.every((h) => h.isCompletedForDay(day));
  }

  /// Returns all logs for today (across all filtered habits), sorted by time.
  List<({DateTime time, Habit habit, double value})> get doneTodayLogs {
    final today = DateTime.now();
    final result = <({DateTime time, Habit habit, double value})>[];
    for (final habit in filteredHabits) {
      for (final log in habit.logs) {
        final d = log.loggedAt;
        if (d.year == today.year &&
            d.month == today.month &&
            d.day == today.day) {
          result.add((time: d, habit: habit, value: log.value));
        }
      }
    }
    result.sort((a, b) => a.time.compareTo(b.time));
    return result;
  }

  /// Day status for calendar colouring.
  DayStatus dayStatus(DateTime day) {
    final mustHabits = filteredHabits
        .where((h) => h.type == HabitType.build && h.isScheduledFor(day))
        .toList();
    if (mustHabits.isEmpty) return DayStatus.empty;
    final completed = mustHabits.where((h) => h.isCompletedForDay(day)).length;
    if (completed == mustHabits.length) return DayStatus.perfect;
    if (completed > 0) return DayStatus.partial;
    return DayStatus.missed;
  }

  OverallState copyWith({
    List<Habit>? habits,
    DateTime? focusMonth,
    String? Function()? selectedHabitFilter,
  }) {
    return OverallState(
      habits: habits ?? this.habits,
      focusMonth: focusMonth ?? this.focusMonth,
      selectedHabitFilter: selectedHabitFilter != null
          ? selectedHabitFilter()
          : this.selectedHabitFilter,
    );
  }

  @override
  List<Object?> get props =>
      [habits, focusMonth, selectedHabitFilter];
}

enum DayStatus { empty, perfect, partial, missed }
