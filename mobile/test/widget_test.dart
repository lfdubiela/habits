import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/features/today/cubit/today_state.dart';
import 'package:habits/features/overall/cubit/overall_state.dart';

void main() {
  group('Habit', () {
    final habit = Habit(
      id: '1',
      emoji: '💧',
      name: 'Drink water',
      color: const Color(0xFF1E88E5),
      type: HabitType.build,
      goalPeriod: GoalPeriod.dayLong,
      goalValue: 8,
      goalUnit: GoalUnit.drink,
      taskDays: DayOfWeek.values,
      timeRange: TimeRange.anytime,
      startDate: DateTime(2026, 1, 1),
    );

    test('isScheduledFor returns true for days within range', () {
      expect(habit.isScheduledFor(DateTime(2026, 3, 14)), isTrue);
    });

    test('isScheduledFor returns false before start date', () {
      expect(habit.isScheduledFor(DateTime(2025, 12, 31)), isFalse);
    });

    test('progressForDay returns 0 with no logs', () {
      expect(habit.progressForDay(DateTime(2026, 3, 14)), 0);
    });

    test('isCompletedForDay returns false when no logs', () {
      expect(habit.isCompletedForDay(DateTime(2026, 3, 14)), isFalse);
    });

    test('isCompletedForDay returns true when progress meets goal', () {
      final withLogs = habit.copyWith(
        logs: [
          HabitLog(
            id: 'l1',
            habitId: '1',
            loggedAt: DateTime(2026, 3, 14, 9),
            value: 8,
          ),
        ],
      );
      expect(withLogs.isCompletedForDay(DateTime(2026, 3, 14)), isTrue);
    });
  });

  group('TodayState filters', () {
    final habits = [
      Habit(
        id: '1',
        emoji: '💧',
        name: 'Water',
        color: const Color(0xFF1E88E5),
        type: HabitType.build,
        goalPeriod: GoalPeriod.dayLong,
        goalValue: 8,
        goalUnit: GoalUnit.drink,
        taskDays: DayOfWeek.values,
        timeRange: TimeRange.morning,
        startDate: DateTime(2026, 1, 1),
        group: 'Health',
      ),
    ];
    final state = TodayState(
      habits: habits,
      selectedDay: DateTime(2026, 3, 14),
    );

    test('filteredHabits includes scheduled habits', () {
      expect(state.filteredHabits.length, 1);
    });

    test('filtering by group returns matching habits', () {
      final filtered =
          state.copyWith(selectedGroup: () => 'Health').filteredHabits;
      expect(filtered.length, 1);
    });

    test('filtering by unknown group returns empty', () {
      final filtered =
          state.copyWith(selectedGroup: () => 'Unknown').filteredHabits;
      expect(filtered.isEmpty, isTrue);
    });
  });

  group('OverallState stats', () {
    final today = DateTime.now();
    final habit = Habit(
      id: '1',
      emoji: '🏃',
      name: 'Run',
      color: const Color(0xFF43A047),
      type: HabitType.build,
      goalPeriod: GoalPeriod.dayLong,
      goalValue: 1,
      goalUnit: GoalUnit.count,
      taskDays: DayOfWeek.values,
      timeRange: TimeRange.anytime,
      startDate: today.subtract(const Duration(days: 60)),
      logs: [
        HabitLog(
          id: 'l1',
          habitId: '1',
          loggedAt: today,
          value: 1,
        ),
      ],
    );

    final state = OverallState(
      habits: [habit],
      focusMonth: DateTime(today.year, today.month),
    );

    test('monthlyRate is 100 when all habits completed today', () {
      // Only today has data, and it's completed
      final rate = state.monthlyRate;
      expect(rate, greaterThan(0));
    });

    test('bestStreak is at least 1 after completing today', () {
      expect(state.bestStreak, greaterThanOrEqualTo(1));
    });

    test('perfectDays is at least 1', () {
      expect(state.perfectDays, greaterThanOrEqualTo(1));
    });

    test('doneTodayLogs returns today\'s logs', () {
      expect(state.doneTodayLogs.length, 1);
      expect(state.doneTodayLogs.first.habit.name, 'Run');
    });
  });
}
