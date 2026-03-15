import 'package:equatable/equatable.dart';
import 'package:habits/core/models/habit.dart';

enum TodayStatusFilter { all, unmet, met }

enum TodayTimeFilter { all, now, anytime, morning, afternoon, evening }

class TodayState extends Equatable {
  const TodayState({
    required this.habits,
    required this.selectedDay,
    this.selectedGroup,
    this.statusFilter = TodayStatusFilter.all,
    this.timeFilter = TodayTimeFilter.all,
  });

  final List<Habit> habits;
  final DateTime selectedDay;
  final String? selectedGroup;
  final TodayStatusFilter statusFilter;
  final TodayTimeFilter timeFilter;

  List<String> get availableGroups {
    return habits
        .where((h) => !h.archived && h.isScheduledFor(selectedDay))
        .expand((h) => h.groups)
        .toSet()
        .toList();
  }

  List<Habit> get filteredHabits {
    var result = habits
        .where((h) => h.isScheduledFor(selectedDay) && !h.archived)
        .toList();

    if (selectedGroup != null) {
      result = result.where((h) => h.groups.contains(selectedGroup)).toList();
    }

    result = switch (statusFilter) {
      TodayStatusFilter.met =>
        result.where((h) => h.isCompletedForDay(selectedDay)).toList(),
      TodayStatusFilter.unmet =>
        result.where((h) => !h.isCompletedForDay(selectedDay)).toList(),
      TodayStatusFilter.all => result,
    };

    result = switch (timeFilter) {
      TodayTimeFilter.morning =>
        result.where((h) => h.timeRange == TimeRange.morning).toList(),
      TodayTimeFilter.afternoon =>
        result.where((h) => h.timeRange == TimeRange.afternoon).toList(),
      TodayTimeFilter.evening =>
        result.where((h) => h.timeRange == TimeRange.evening).toList(),
      TodayTimeFilter.anytime =>
        result.where((h) => h.timeRange == TimeRange.anytime).toList(),
      TodayTimeFilter.now || TodayTimeFilter.all => result,
    };

    // Sort: Morning → Afternoon → Evening → Anytime, then alphabetically
    const order = {
      TimeRange.morning: 0,
      TimeRange.afternoon: 1,
      TimeRange.evening: 2,
      TimeRange.anytime: 3,
    };
    result.sort((a, b) {
      final cmp = order[a.timeRange]!.compareTo(order[b.timeRange]!);
      if (cmp != 0) return cmp;
      return a.name.compareTo(b.name);
    });

    return result;
  }

  TodayState copyWith({
    List<Habit>? habits,
    DateTime? selectedDay,
    String? Function()? selectedGroup,
    TodayStatusFilter? statusFilter,
    TodayTimeFilter? timeFilter,
  }) {
    return TodayState(
      habits: habits ?? this.habits,
      selectedDay: selectedDay ?? this.selectedDay,
      selectedGroup:
          selectedGroup != null ? selectedGroup() : this.selectedGroup,
      statusFilter: statusFilter ?? this.statusFilter,
      timeFilter: timeFilter ?? this.timeFilter,
    );
  }

  @override
  List<Object?> get props =>
      [habits, selectedDay, selectedGroup, statusFilter, timeFilter];
}
