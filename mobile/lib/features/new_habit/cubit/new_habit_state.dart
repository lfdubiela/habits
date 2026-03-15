import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:habits/core/models/habit.dart';

class NewHabitDraft extends Equatable {
  const NewHabitDraft({
    this.emoji = '⭐',
    this.name = '',
    this.description,
    this.color = const Color(0xFF3ECFB2),
    this.groups = const [],
    this.swipeAction = SwipeAction.keypad,
    this.type = HabitType.build,
    this.goalPeriod = GoalPeriod.dayLong,
    this.goalValue = 1,
    this.goalUnit = GoalUnit.count,
    this.taskDays = const [
      DayOfWeek.monday,
      DayOfWeek.tuesday,
      DayOfWeek.wednesday,
      DayOfWeek.thursday,
      DayOfWeek.friday,
      DayOfWeek.saturday,
      DayOfWeek.sunday,
    ],
    this.completionGoal,
    this.timeRange = TimeRange.anytime,
    this.remindersEnabled = false,
    this.reminders = const [],
    this.showMemoAfterCompletion = false,
    this.startDate,
    this.endDate,
  });

  factory NewHabitDraft.fromHabit(Habit h) => NewHabitDraft(
        emoji: h.emoji,
        name: h.name,
        description: h.description,
        color: h.color,
        groups: h.groups,
        swipeAction: h.swipeAction,
        type: h.type,
        goalPeriod: h.goalPeriod,
        goalValue: h.goalValue,
        goalUnit: h.goalUnit,
        taskDays: h.taskDays,
        timeRange: h.timeRange,
        remindersEnabled: h.remindersEnabled,
        reminders: h.reminders,
        showMemoAfterCompletion: h.showMemoAfterCompletion,
        completionGoal: h.completionGoal,
        startDate: h.startDate,
        endDate: h.endDate,
      );

  factory NewHabitDraft.fromJson(Map<String, dynamic> json) => NewHabitDraft(
        emoji: json['emoji'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        color: Color(json['color'] as int),
        groups: (json['groups'] as List<dynamic>? ?? [])
            .map((g) => g as String)
            .toList(),
        swipeAction: SwipeAction.values
            .byName((json['swipeAction'] as String?) ?? 'keypad'),
        type: HabitType.values.byName(json['type'] as String),
        goalPeriod: GoalPeriod.values.byName(json['goalPeriod'] as String),
        goalValue: (json['goalValue'] as num).toDouble(),
        goalUnit: GoalUnit.values.byName(json['goalUnit'] as String),
        taskDays: (json['taskDays'] as List<dynamic>)
            .map((d) => DayOfWeek.values.byName(d as String))
            .toList(),
        completionGoal: json['completionGoal'] as int?,
        timeRange: TimeRange.values.byName(json['timeRange'] as String),
        remindersEnabled: json['remindersEnabled'] as bool,
        reminders: (json['reminders'] as List<dynamic>)
            .map((r) => Reminder.fromJson(r as Map<String, dynamic>))
            .toList(),
        showMemoAfterCompletion: json['showMemoAfterCompletion'] as bool,
        startDate: json['startDate'] != null
            ? DateTime.parse(json['startDate'] as String)
            : null,
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
      );

  final String emoji;
  final String name;
  final String? description;
  final Color color;
  final List<String> groups;
  final SwipeAction swipeAction;
  final HabitType type;
  final GoalPeriod goalPeriod;
  final double goalValue;
  final GoalUnit goalUnit;
  final List<DayOfWeek> taskDays;
  final int? completionGoal;
  final TimeRange timeRange;
  final bool remindersEnabled;
  final List<Reminder> reminders;
  final bool showMemoAfterCompletion;
  final DateTime? startDate;
  final DateTime? endDate;

  bool get isNameValid => name.length >= 2 && name.length <= 40;

  String get goalSummary {
    final period = switch (goalPeriod) {
      GoalPeriod.dayLong => 'Day',
      GoalPeriod.weekLong => 'Week',
      GoalPeriod.monthLong => 'Month',
    };
    final unit = switch (goalUnit) {
      GoalUnit.count => 'count',
      GoalUnit.steps => 'steps',
      GoalUnit.meters => 'm',
      GoalUnit.kilometers => 'km',
      GoalUnit.miles => 'mi',
      GoalUnit.milliliters => 'ml',
      GoalUnit.ounces => 'oz',
      GoalUnit.calories => 'Cal',
      GoalUnit.grams => 'g',
      GoalUnit.milligrams => 'mg',
      GoalUnit.drink => 'drink',
      GoalUnit.custom => 'custom',
      GoalUnit.time => 'min',
    };
    return '*Complete ${goalValue.toInt()} $unit each $period';
  }

  Map<String, dynamic> toJson() => {
        'emoji': emoji,
        'name': name,
        'description': description,
        'color': color.toARGB32(),
        'groups': groups,
        'swipeAction': swipeAction.name,
        'type': type.name,
        'goalPeriod': goalPeriod.name,
        'goalValue': goalValue,
        'goalUnit': goalUnit.name,
        'taskDays': taskDays.map((d) => d.name).toList(),
        'completionGoal': completionGoal,
        'timeRange': timeRange.name,
        'remindersEnabled': remindersEnabled,
        'reminders': reminders.map((r) => r.toJson()).toList(),
        'showMemoAfterCompletion': showMemoAfterCompletion,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
      };

  NewHabitDraft copyWith({
    String? emoji,
    String? name,
    String? Function()? description,
    Color? color,
    List<String>? groups,
    SwipeAction? swipeAction,
    HabitType? type,
    GoalPeriod? goalPeriod,
    double? goalValue,
    GoalUnit? goalUnit,
    List<DayOfWeek>? taskDays,
    int? Function()? completionGoal,
    TimeRange? timeRange,
    bool? remindersEnabled,
    List<Reminder>? reminders,
    bool? showMemoAfterCompletion,
    DateTime? Function()? startDate,
    DateTime? Function()? endDate,
  }) {
    return NewHabitDraft(
      emoji: emoji ?? this.emoji,
      name: name ?? this.name,
      description: description != null ? description() : this.description,
      color: color ?? this.color,
      groups: groups ?? this.groups,
      swipeAction: swipeAction ?? this.swipeAction,
      type: type ?? this.type,
      goalPeriod: goalPeriod ?? this.goalPeriod,
      goalValue: goalValue ?? this.goalValue,
      goalUnit: goalUnit ?? this.goalUnit,
      taskDays: taskDays ?? this.taskDays,
      completionGoal:
          completionGoal != null ? completionGoal() : this.completionGoal,
      timeRange: timeRange ?? this.timeRange,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminders: reminders ?? this.reminders,
      showMemoAfterCompletion:
          showMemoAfterCompletion ?? this.showMemoAfterCompletion,
      startDate: startDate != null ? startDate() : this.startDate,
      endDate: endDate != null ? endDate() : this.endDate,
    );
  }

  @override
  List<Object?> get props => [
        emoji,
        name,
        description,
        color,
        groups,
        swipeAction,
        type,
        goalPeriod,
        goalValue,
        goalUnit,
        taskDays,
        completionGoal,
        timeRange,
        remindersEnabled,
        reminders,
        showMemoAfterCompletion,
        startDate,
        endDate,
      ];
}
