import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/data/habit_repository.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/features/new_habit/cubit/new_habit_state.dart';
import 'package:uuid/uuid.dart';

class NewHabitCubit extends Cubit<NewHabitDraft> {
  NewHabitCubit(
    this._repo, {
    String? initialEmoji,
    String? initialName,
    NewHabitDraft? initialDraft,
  }) : super(
          initialDraft ??
              NewHabitDraft(
                emoji: initialEmoji ?? '⭐',
                name: initialName ?? '',
                startDate: DateTime.now(),
              ),
        );

  final HabitRepository _repo;

  Future<void> init() async {
    final json = await _repo.loadDraft();
    if (json != null) {
      emit(NewHabitDraft.fromJson(json));
    }
  }

  void _save() => unawaited(_repo.saveDraft(state.toJson()));

  void setEmoji(String emoji) {
    emit(state.copyWith(emoji: emoji));
    _save();
  }

  void setName(String name) {
    emit(state.copyWith(name: name));
    _save();
  }

  void setDescription(String? desc) {
    emit(state.copyWith(description: () => desc));
    _save();
  }

  void setColor(Color color) {
    emit(state.copyWith(color: color));
    _save();
  }

  void setGroups(List<String> groups) {
    emit(state.copyWith(groups: groups));
    _save();
  }

  void addReminder(Reminder reminder) {
    emit(state.copyWith(reminders: [...state.reminders, reminder]));
    _save();
  }

  void removeReminder(String id) {
    emit(
      state.copyWith(
        reminders: state.reminders.where((r) => r.id != id).toList(),
      ),
    );
    _save();
  }

  void setSwipeAction(SwipeAction action) {
    emit(state.copyWith(swipeAction: action));
    _save();
  }

  void setType(HabitType type) {
    emit(state.copyWith(type: type));
    _save();
  }

  void setGoalPeriod(GoalPeriod period) {
    emit(state.copyWith(goalPeriod: period));
    _save();
  }

  void setGoalValue(double value) {
    emit(state.copyWith(goalValue: value));
    _save();
  }

  void setGoalUnit(GoalUnit unit) {
    emit(state.copyWith(goalUnit: unit));
    _save();
  }

  void setTaskDays(List<DayOfWeek> days) {
    emit(state.copyWith(taskDays: days));
    _save();
  }

  void setTimeRange(TimeRange range) {
    emit(state.copyWith(timeRange: range));
    _save();
  }

  void setRemindersEnabled({required bool enabled}) {
    emit(state.copyWith(remindersEnabled: enabled));
    _save();
  }

  void setShowMemo({required bool show}) {
    emit(state.copyWith(showMemoAfterCompletion: show));
    _save();
  }

  void setStartDate(DateTime date) {
    emit(state.copyWith(startDate: () => date));
    _save();
  }

  void setEndDate(DateTime? date) {
    emit(state.copyWith(endDate: () => date));
    _save();
  }

  Habit build() {
    unawaited(_repo.clearDraft());
    return Habit(
      id: const Uuid().v4(),
      emoji: state.emoji,
      name: state.name,
      description: state.description,
      color: state.color,
      groups: state.groups,
      swipeAction: state.swipeAction,
      type: state.type,
      goalPeriod: state.goalPeriod,
      goalValue: state.goalValue,
      goalUnit: state.goalUnit,
      taskDays: state.taskDays,
      timeRange: state.timeRange,
      remindersEnabled: state.remindersEnabled,
      showMemoAfterCompletion: state.showMemoAfterCompletion,
      completionGoal: state.completionGoal,
      startDate: state.startDate ?? DateTime.now(),
      endDate: state.endDate,
    );
  }

  Habit buildEdited(String id) {
    return Habit(
      id: id,
      emoji: state.emoji,
      name: state.name,
      description: state.description,
      color: state.color,
      groups: state.groups,
      swipeAction: state.swipeAction,
      type: state.type,
      goalPeriod: state.goalPeriod,
      goalValue: state.goalValue,
      goalUnit: state.goalUnit,
      taskDays: state.taskDays,
      timeRange: state.timeRange,
      remindersEnabled: state.remindersEnabled,
      reminders: state.reminders,
      showMemoAfterCompletion: state.showMemoAfterCompletion,
      completionGoal: state.completionGoal,
      startDate: state.startDate ?? DateTime.now(),
      endDate: state.endDate,
    );
  }
}
