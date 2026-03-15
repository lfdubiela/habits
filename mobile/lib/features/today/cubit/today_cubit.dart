import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/data/habit_repository.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/features/today/cubit/today_state.dart';
import 'package:uuid/uuid.dart';

class TodayCubit extends Cubit<TodayState> {
  TodayCubit(this._repo)
      : super(
          TodayState(
            habits: const [],
            selectedDay: DateTime.now(),
          ),
        );

  final HabitRepository _repo;

  Future<void> init() async {
    final habits = await _repo.loadHabits();
    emit(state.copyWith(habits: habits));
  }

  void selectDay(DateTime day) => emit(state.copyWith(selectedDay: day));

  void selectGroup(String? group) =>
      emit(state.copyWith(selectedGroup: () => group));

  void setStatusFilter(TodayStatusFilter filter) =>
      emit(state.copyWith(statusFilter: filter));

  void setTimeFilter(TodayTimeFilter filter) =>
      emit(state.copyWith(timeFilter: filter));

  void logValue(String habitId, double value) {
    final now = DateTime.now();
    final log = HabitLog(
      id: const Uuid().v4(),
      habitId: habitId,
      loggedAt: DateTime(
        state.selectedDay.year,
        state.selectedDay.month,
        state.selectedDay.day,
        now.hour,
        now.minute,
      ),
      value: value,
    );

    final habits = state.habits.map((h) {
      if (h.id != habitId) return h;
      return h.copyWith(logs: [...h.logs, log]);
    }).toList();

    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  void deleteLog(String habitId, String logId) {
    final habits = state.habits.map((h) {
      if (h.id != habitId) return h;
      return h.copyWith(logs: h.logs.where((l) => l.id != logId).toList());
    }).toList();
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  void addHabit(Habit habit) {
    final habits = [...state.habits, habit];
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  void deleteHabit(String habitId) {
    final habits = state.habits.where((h) => h.id != habitId).toList();
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  /// Clears all logs for [habitId] on [day].
  void deleteLogsForDay(String habitId, DateTime day) {
    final habits = state.habits.map((h) {
      if (h.id != habitId) return h;
      final logs = h.logs.where((l) {
        final d = l.loggedAt;
        return !(d.year == day.year && d.month == day.month && d.day == day.day);
      }).toList();
      return h.copyWith(logs: logs);
    }).toList();
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  /// Archives the habit (hides from future days, keeps history).
  void archiveHabit(String habitId) {
    final habits = state.habits.map((h) {
      if (h.id != habitId) return h;
      return h.copyWith(archived: true);
    }).toList();
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  /// Sets endDate to yesterday so habit disappears from today forward.
  void removeHabitFromFollowingDays(String habitId) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final habits = state.habits.map((h) {
      if (h.id != habitId) return h;
      return h.copyWith(
        endDate: DateTime(yesterday.year, yesterday.month, yesterday.day),
      );
    }).toList();
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  /// Replaces a habit with an updated version (for editing).
  void updateHabit(Habit updated) {
    final habits = state.habits
        .map((h) => h.id == updated.id ? updated.copyWith(logs: h.logs) : h)
        .toList();
    emit(state.copyWith(habits: habits));
    unawaited(_repo.saveHabits(habits));
  }

  /// Reorders habits by moving the item at [oldIndex] to [newIndex].
  void reorderHabits(int oldIndex, int newIndex) {
    final list = List<Habit>.from(state.habits);
    final insertAt = newIndex > oldIndex ? newIndex - 1 : newIndex;
    final item = list.removeAt(oldIndex);
    list.insert(insertAt, item);
    emit(state.copyWith(habits: list));
    unawaited(_repo.saveHabits(list));
  }
}
