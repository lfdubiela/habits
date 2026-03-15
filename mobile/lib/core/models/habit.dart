import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum HabitType {
  // "must" — must reach goal to complete
  build,
  // "silent" — doing nothing = complete; exceeding goal = failure
  quit,
}

enum GoalPeriod { dayLong, weekLong, monthLong }

enum GoalUnit {
  count,
  steps,
  meters,
  kilometers,
  miles,
  milliliters,
  ounces,
  calories,
  grams,
  milligrams,
  drink,
  custom,
  time,
}

enum TimeRange { anytime, morning, afternoon, evening }

enum DayOfWeek { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

enum SwipeAction { keypad, logOne }

class Reminder extends Equatable {
  const Reminder({
    required this.id,
    required this.time,
    this.description = 'You can do it!',
  });

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] as String,
        time: TimeOfDay(
          hour: json['hour'] as int,
          minute: json['minute'] as int,
        ),
        description: json['description'] as String,
      );

  final String id;
  final TimeOfDay time;
  final String description;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': time.hour,
        'minute': time.minute,
        'description': description,
      };

  @override
  List<Object?> get props => [id, time, description];
}

class HabitLog extends Equatable {
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.loggedAt,
    required this.value,
  });

  factory HabitLog.fromJson(Map<String, dynamic> json) => HabitLog(
        id: json['id'] as String,
        habitId: json['habitId'] as String,
        loggedAt: DateTime.parse(json['loggedAt'] as String),
        value: (json['value'] as num).toDouble(),
      );

  final String id;
  final String habitId;
  final DateTime loggedAt;
  final double value;

  Map<String, dynamic> toJson() => {
        'id': id,
        'habitId': habitId,
        'loggedAt': loggedAt.toIso8601String(),
        'value': value,
      };

  @override
  List<Object?> get props => [id, habitId, loggedAt, value];
}

class Habit extends Equatable {
  const Habit({
    required this.id,
    required this.emoji,
    required this.name,
    required this.color,
    required this.type,
    required this.goalPeriod,
    required this.goalValue,
    required this.goalUnit,
    required this.taskDays,
    required this.timeRange,
    required this.startDate,
    this.description,
    this.groups = const [],
    this.swipeAction = SwipeAction.keypad,
    this.completionGoal,
    this.remindersEnabled = false,
    this.reminders = const [],
    this.showMemoAfterCompletion = false,
    this.endDate,
    this.logs = const [],
    this.archived = false,
  });

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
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
        timeRange: TimeRange.values.byName(json['timeRange'] as String),
        remindersEnabled: json['remindersEnabled'] as bool,
        reminders: (json['reminders'] as List<dynamic>)
            .map((r) => Reminder.fromJson(r as Map<String, dynamic>))
            .toList(),
        showMemoAfterCompletion: json['showMemoAfterCompletion'] as bool,
        completionGoal: json['completionGoal'] as int?,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        logs: (json['logs'] as List<dynamic>)
            .map((l) => HabitLog.fromJson(l as Map<String, dynamic>))
            .toList(),
        archived: (json['archived'] as bool?) ?? false,
      );

  final String id;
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
  final TimeRange timeRange;
  final bool remindersEnabled;
  final List<Reminder> reminders;
  final bool showMemoAfterCompletion;
  final int? completionGoal;
  final DateTime startDate;
  final DateTime? endDate;
  final List<HabitLog> logs;
  final bool archived;

  Map<String, dynamic> toJson() => {
        'id': id,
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
        'timeRange': timeRange.name,
        'remindersEnabled': remindersEnabled,
        'reminders': reminders.map((r) => r.toJson()).toList(),
        'showMemoAfterCompletion': showMemoAfterCompletion,
        'completionGoal': completionGoal,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'logs': logs.map((l) => l.toJson()).toList(),
        'archived': archived,
      };

  double progressForDay(DateTime day) {
    final dayLogs = logs.where((l) {
      final d = l.loggedAt;
      return d.year == day.year && d.month == day.month && d.day == day.day;
    });
    return dayLogs.fold(0, (sum, l) => sum + l.value);
  }

  bool isCompletedForDay(DateTime day) {
    if (type == HabitType.quit) {
      // silent: complete if nothing logged (or progress <= goal)
      return progressForDay(day) <= goalValue;
    }
    return progressForDay(day) >= goalValue;
  }

  bool isScheduledFor(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    if (d.isBefore(start)) return false;
    if (endDate != null) {
      final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (d.isAfter(end)) return false;
    }
    if (taskDays.length == 7) return true;
    final weekday = DayOfWeek.values[(day.weekday - 1) % 7];
    return taskDays.contains(weekday);
  }

  String get goalUnitLabel {
    return switch (goalUnit) {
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
  }

  Habit copyWith({
    String? emoji,
    String? name,
    String? description,
    Color? color,
    List<String>? groups,
    SwipeAction? swipeAction,
    HabitType? type,
    GoalPeriod? goalPeriod,
    double? goalValue,
    GoalUnit? goalUnit,
    List<DayOfWeek>? taskDays,
    TimeRange? timeRange,
    bool? remindersEnabled,
    List<Reminder>? reminders,
    bool? showMemoAfterCompletion,
    int? completionGoal,
    DateTime? startDate,
    DateTime? endDate,
    List<HabitLog>? logs,
    bool? archived,
  }) {
    return Habit(
      id: id,
      emoji: emoji ?? this.emoji,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      groups: groups ?? this.groups,
      swipeAction: swipeAction ?? this.swipeAction,
      type: type ?? this.type,
      goalPeriod: goalPeriod ?? this.goalPeriod,
      goalValue: goalValue ?? this.goalValue,
      goalUnit: goalUnit ?? this.goalUnit,
      taskDays: taskDays ?? this.taskDays,
      timeRange: timeRange ?? this.timeRange,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminders: reminders ?? this.reminders,
      showMemoAfterCompletion:
          showMemoAfterCompletion ?? this.showMemoAfterCompletion,
      completionGoal: completionGoal ?? this.completionGoal,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      logs: logs ?? this.logs,
      archived: archived ?? this.archived,
    );
  }

  @override
  List<Object?> get props => [
        id,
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
        timeRange,
        remindersEnabled,
        reminders,
        showMemoAfterCompletion,
        completionGoal,
        startDate,
        endDate,
        logs,
        archived,
      ];
}
